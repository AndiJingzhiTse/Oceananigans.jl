module OceananigansCUTENSORExt

using CUDA: CuArray, CUDABackend
using cuTENSOR: cuTENSOR, CuTensorPlan
using Oceananigans.Architectures: GPU

import Oceananigans.Solvers as SO

#####
##### Planned cuTENSOR transposes around GPU y-FFTs
#####
##### On a CUDA GPU, a transform along y alone permutes its array with (2, 1, 3) before and after
##### the FFT (see `apply_transform!`). With cuTENSOR loaded, `plan_transpose` builds the cuTENSOR
##### plans for both directions once, when the solver plans its transforms, and every transform
##### then executes those plans. Without cuTENSOR, CUDA GPUs keep `batched_transpose!`.
#####
##### cuTENSOR computes B = α A, even for α = 1. For complex arrays that is a complex multiply,
##### (a + bi)(1 + 0i), which turns some signed zeros into +0.0 and an infinity or NaN in one part
##### into NaN in the other. A transpose must move values unchanged, so the plans for a complex
##### array permute its real view, of size (2, Nx, Ny, Nz), with a real α = 1.
#####

# The array that cuTENSOR permutes, and its modes, for an array with modes `modes`
real_view(A::CuArray{<:Real}) = A
real_view(A::CuArray{Complex{R}}) where R = reshape(reinterpret(R, A), 2, size(A)...)

real_view_modes(::CuArray{<:Real}, modes) = modes
real_view_modes(::CuArray{<:Complex}, modes) = ['c'; modes]

"""
    CuTensorTranspose{T}

cuTENSOR plans for `B[j, i, k] = A[i, j, k]` (`forward`) and for its inverse (`backward`), where `A`
has size `size` and `B` has size `transposed_size`, both with element type `T`. For complex `T`
the plans permute the real views of `A` and `B`.
"""
struct CuTensorTranspose{T}
    permutation :: NTuple{3, Int}
    size :: NTuple{3, Int}
    transposed_size :: NTuple{3, Int}
    forward :: CuTensorPlan
    backward :: CuTensorPlan
end

const CuTensorElement = Union{Float16, Float32, Float64, ComplexF32, ComplexF64}

function SO.plan_transpose(::GPU{<:CUDABackend}, storage::CuArray{T, 3}, permutation) where T <: CuTensorElement
    permutation == (2, 1, 3) || return permutation

    Nx, Ny, Nz = size(storage)
    transposed_size = (Ny, Nx, Nz)
    # The plans depend only on sizes, strides and element type, so a reshape of `storage` describes `B`.
    transposed = reshape(storage, transposed_size)
    A, B = real_view(storage), real_view(transposed)
    A_modes = real_view_modes(storage, ['i', 'j', 'k'])
    B_modes = real_view_modes(storage, ['j', 'i', 'k'])
    identity = cuTENSOR.CUTENSOR_OP_IDENTITY
    forward  = cuTENSOR.plan_permutation(A, A_modes, identity, B, B_modes)
    backward = cuTENSOR.plan_permutation(B, B_modes, identity, A, A_modes)

    return CuTensorTranspose{T}(permutation, size(storage), transposed_size, forward, backward)
end

SO.transpose_permutation(transpose::CuTensorTranspose) = transpose.permutation

function SO.permute_dimensions!(B::CuArray{T, 3}, A::CuArray{T, 3}, transpose::CuTensorTranspose{T}, arch::GPU) where T
    if size(A) == transpose.size && size(B) == transpose.transposed_size
        cuTENSOR.permute!(transpose.forward, one(real(T)), real_view(A), real_view(B))
    else # not the arrays the plans describe
        SO.permute_dimensions!(B, A, transpose.permutation, arch)
    end
    return nothing
end

function SO.unpermute_dimensions!(A::CuArray{T, 3}, B::CuArray{T, 3}, transpose::CuTensorTranspose{T}, arch::GPU) where T
    if size(A) == transpose.size && size(B) == transpose.transposed_size
        cuTENSOR.permute!(transpose.backward, one(real(T)), real_view(B), real_view(A))
    else # not the arrays the plans describe
        SO.unpermute_dimensions!(A, B, transpose.permutation, arch)
    end
    return nothing
end

# Arrays of another type or element type than the plans'. `arch` is typed in every method so that
# none is ambiguous with `permute_dimensions!(B, A, permutation, ::GPU)`.
SO.permute_dimensions!(B, A, transpose::CuTensorTranspose, arch::GPU) =
    SO.permute_dimensions!(B, A, transpose.permutation, arch)

SO.unpermute_dimensions!(A, B, transpose::CuTensorTranspose, arch::GPU) =
    SO.unpermute_dimensions!(A, B, transpose.permutation, arch)

end # module
