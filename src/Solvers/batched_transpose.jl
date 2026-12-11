using KernelAbstractions: @localmem, @synchronize
using Oceananigans.Architectures: device

#####
##### Shared-memory tiled transpose of the first two dimensions, B[j, i, k] = A[i, j, k]
#####
##### GPU y-transforms permute the y-pencil with `permutedims!(B, A, (2, 1, 3))` so that cuFFT runs
##### along the contiguous dimension 1 (see `apply_transform!`). GPUArrays' generic `permutedims!`
##### reads A contiguously but writes B with a stride of size(B, 1) elements, so every warp
##### scatters its writes over 32 memory segments. Here each workgroup reads a
##### transpose_tile_size × transpose_tile_size tile of A along its contiguous dimension into shared
##### memory, and writes the tile out along the contiguous dimension of B, so both global reads and
##### global writes are coalesced. The tile has one extra row so that reading a tile row, a stride of
##### transpose_tile_size + 1 elements in shared memory, does not hit the same shared-memory bank
##### from every thread of a warp.
#####

const transpose_tile_size = 32

# Threads per tile column. Each thread moves transpose_tile_size ÷ transpose_tile_rows elements.
const transpose_tile_rows = 8

@kernel function _batched_transpose!(B, A)
    tile = @localmem eltype(A) (transpose_tile_size + 1, transpose_tile_size)

    # Read: consecutive threads t take consecutive i, the contiguous dimension of A.
    tile_i, tile_j, k = @index(Group, NTuple)
    t, r = @index(Local, NTuple)
    Nx, Ny = size(A, 1), size(A, 2)

    i = (tile_i - 1) * transpose_tile_size + t
    for n in 0:(transpose_tile_size ÷ transpose_tile_rows - 1)
        s = r + n * transpose_tile_rows
        j = (tile_j - 1) * transpose_tile_size + s
        if i <= Nx && j <= Ny
            @inbounds tile[t, s] = A[i, j, k]
        end
    end

    @synchronize

    # Write: consecutive threads t take consecutive j, the contiguous dimension of B.
    # Indices are recomputed after @synchronize, which the CPU backend needs.
    tile_i, tile_j, k = @index(Group, NTuple)
    t, r = @index(Local, NTuple)
    Nx, Ny = size(A, 1), size(A, 2)

    j = (tile_j - 1) * transpose_tile_size + t
    for n in 0:(transpose_tile_size ÷ transpose_tile_rows - 1)
        s = r + n * transpose_tile_rows
        i = (tile_i - 1) * transpose_tile_size + s
        if i <= Nx && j <= Ny
            @inbounds B[j, i, k] = tile[s, t]
        end
    end
end

"""
$(TYPEDSIGNATURES)

Set `B[j, i, k] = A[i, j, k]` for every `i, j, k`: the same result as
`permutedims!(B, A, (2, 1, 3))`, computed with a shared-memory tiled kernel whose global
reads and writes are both coalesced. `A` and `B` are 3D arrays on the same architecture with
`size(B) == (size(A, 2), size(A, 1), size(A, 3))`; they must not share memory.
"""
function batched_transpose!(B, A)
    Nx, Ny, Nz = size(A)
    size(B) == (Ny, Nx, Nz) ||
        throw(DimensionMismatch("batched_transpose! needs size(B) == $((Ny, Nx, Nz)), got $(size(B))"))

    workgroup = (transpose_tile_size, transpose_tile_rows, 1)
    worksize = (transpose_tile_size * cld(Nx, transpose_tile_size),
                transpose_tile_rows * cld(Ny, transpose_tile_size), Nz)

    _batched_transpose!(device(architecture(A)), workgroup)(B, A; ndrange = worksize)

    return B
end

"""
$(TYPEDSIGNATURES)

Compute `permutedims!(B, A, permutation)` on architecture `arch`. On a `GPU`, the `(2, 1, 3)`
permutation that y-transforms make around every FFT uses [`batched_transpose!`](@ref).
Other architectures, such as `ReactantState`, whose arrays are traced rather than launched on,
use `permutedims!`.
"""
function permute_dimensions!(B, A, permutation, arch)
    permutedims!(B, A, permutation)
    return nothing
end

function permute_dimensions!(B, A, permutation, arch::GPU)
    if permutation == (2, 1, 3)
        batched_transpose!(B, A)
    else
        permutedims!(B, A, permutation)
    end
    return nothing
end

"""
$(TYPEDSIGNATURES)

Undo [`permute_dimensions!`](@ref): set `A` so that `permute_dimensions!(B, A, permutation, arch)`
would give `B`.
"""
unpermute_dimensions!(A, B, permutation, arch) = permute_dimensions!(A, B, invperm(permutation), arch)

#####
##### Planned transposes
#####
##### `DiscreteTransform` stores what `plan_transpose` returns and passes it to `permute_dimensions!`
##### and `unpermute_dimensions!` every time it transposes. By default that is the permutation
##### itself. Extensions can return a planned permutation instead, built once when the solver is
##### planned: OceananigansCUTENSORExt returns cuTENSOR plans on CUDA GPUs when cuTENSOR is loaded.
#####

"""
$(TYPEDSIGNATURES)

Return the transpose that a transform of `storage` passes to [`permute_dimensions!`](@ref) and
[`unpermute_dimensions!`](@ref): by default `permutation` itself. Architecture extensions may return
a planned permutation instead; [`transpose_permutation`](@ref) recovers the permutation from it.
`storage` is the array that the transform permutes, or `nothing` if it is not known.
"""
plan_transpose(arch, storage, permutation) = permutation

"""
$(TYPEDSIGNATURES)

Return the permutation of the dimensions that `transpose`, as returned by [`plan_transpose`](@ref),
performs.
"""
transpose_permutation(permutation::Tuple) = permutation
