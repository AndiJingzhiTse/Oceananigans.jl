include(joinpath(@__DIR__, "..", "setup", "dependencies_for_runtests.jl"))

using Random: Xoshiro
using Oceananigans.Solvers: DiscreteTransform, apply_transforms!, plan_transpose, transpose_permutation,
                            permute_dimensions!, unpermute_dimensions!

# OceananigansCUTENSORExt loads with CUDA and cuTENSOR. Without cuTENSOR in the environment only the
# default (unplanned) path is tested.
const cutensor_available = Base.find_package("cuTENSOR") !== nothing
cutensor_available && @eval using cuTENSOR

# isequal tells -0.0 from 0.0 and takes every NaN as equal (a NaN's payload need not survive)
bitwise_equal(a, b) = size(a) == size(b) && all(isequal.(a, b))

# Values that a transpose must move unchanged, though arithmetic would change them: signed zeros,
# an infinity and a NaN (which a complex multiply by 1 spreads to the other part), and subnormals
function special_values(T)
    R = real(T)
    T <: Real && return T[-zero(T), T(-Inf), T(NaN), nextfloat(zero(T))]
    return T[T(-0.0, -0.0), T(0.0, -0.0), T(-Inf, -0.0), T(NaN, 1), T(nextfloat(zero(R)), -floatmin(R) / 4)]
end

# Random values, then the special values from the first element on and also in the last element
function test_array(T, sz)
    A = rand(Xoshiro(1), T, sz...)
    specials = special_values(T)
    n = min(length(A), length(specials))
    A[1:n] .= specials[1:n]
    length(A) > n && (A[end] = specials[3])
    return A
end

@testset "Planned transposes" begin
    @info "Testing planned transposes (cuTENSOR available: $cutensor_available)..."

    for arch in archs
        @testset "Default plan [$(typeof(arch))]" begin
            # Without a plan-providing extension, or for other permutations, the plan is the permutation
            @test plan_transpose(arch, nothing, (2, 1, 3)) == (2, 1, 3)
            @test transpose_permutation((2, 1, 3)) == (2, 1, 3)
            storage = on_architecture(arch, zeros(Float32, 4, 5, 2))
            @test plan_transpose(arch, storage, (1, 3, 2)) == (1, 3, 2)
        end
    end

    extension = Base.get_extension(Oceananigans, :OceananigansCUTENSORExt)
    cuda_extension = Base.get_extension(Oceananigans, :OceananigansCUDAExt)
    cuda_archs = isnothing(cuda_extension) ? [] : [arch for arch in archs if arch isa cuda_extension.CUDAGPU]

    if cutensor_available && !isnothing(extension) && !isempty(cuda_archs)
        sizes = [(1, 1, 1), (32, 32, 1), (33, 31, 2), (7, 70, 3), (64, 40, 5)]

        for arch in cuda_archs, T in (Float32, Float64, ComplexF32, ComplexF64), sz in sizes
            @testset "cuTENSOR transpose [$T, $sz]" begin
                A_host = test_array(T, sz)
                A = on_architecture(arch, A_host)
                B = on_architecture(arch, zeros(T, sz[2], sz[1], sz[3]))

                transpose = plan_transpose(arch, A, (2, 1, 3))
                @test transpose isa extension.CuTensorTranspose{T}
                @test transpose_permutation(transpose) == (2, 1, 3)

                permute_dimensions!(B, A, transpose, arch)
                @test bitwise_equal(Array(B), permutedims(A_host, (2, 1, 3)))

                fill!(A, zero(T))
                unpermute_dimensions!(A, B, transpose, arch)
                @test bitwise_equal(Array(A), A_host)

                # Arrays of another size than the plans' are transposed without the plans
                C_host = test_array(T, (5, 3, 2))
                C = on_architecture(arch, C_host)
                D = on_architecture(arch, zeros(T, 3, 5, 2))
                permute_dimensions!(D, C, transpose, arch)
                @test bitwise_equal(Array(D), permutedims(C_host, (2, 1, 3)))
            end
        end

        # A solver whose y-transform runs on its own, so it transposes: (Bounded, Periodic, Bounded)
        # is not batched on the GPU. Its y-transforms must hold the plans built at construction, and
        # must give the same bits as the same transforms without the plans.
        for arch in cuda_archs, (Nx, Ny) in ((16, 16), (16, 24))
            @testset "FFTBasedPoissonSolver y-transform with cuTENSOR plans [$Nx×$Ny]" begin
                grid = RectilinearGrid(arch; size=(Nx, Ny, 8), extent=(1, 1, 1),
                                       topology=(Bounded, Periodic, Bounded))
                solver = FFTBasedPoissonSolver(grid)

                for transforms in (solver.transforms.forward, solver.transforms.backward)
                    y = only(t for t in transforms if t.dims == 2)
                    @test y.transpose_dims isa extension.CuTensorTranspose

                    unplanned = DiscreteTransform(y.plan, y.grid, y.direction, y.dims, y.topology,
                                                  y.normalization, y.twiddle_factors,
                                                  transpose_permutation(y.transpose_dims))

                    # Only finite special values (signed zeros, subnormals), so that the FFT stays finite
                    input = rand(Xoshiro(1), eltype(solver.storage), size(solver.storage)...)
                    finite = filter(isfinite, special_values(eltype(input)))
                    input[1:length(finite)] .= finite
                    planned_result = on_architecture(arch, copy(input))
                    unplanned_result = on_architecture(arch, copy(input))
                    apply_transforms!((y,), planned_result, similar(solver.buffer))
                    apply_transforms!((unplanned,), unplanned_result, similar(solver.buffer))
                    @test bitwise_equal(Array(planned_result), Array(unplanned_result))
                end
            end
        end
    end
end
