include(joinpath(@__DIR__, "..", "setup", "dependencies_for_runtests.jl"))

using Random: Xoshiro
using Oceananigans.Solvers: batched_transpose!, permute_dimensions!

@testset "Batched transpose" begin
    @info "Testing batched_transpose!..."

    # Sizes smaller than, equal to and larger than the 32 × 32 tile, not all multiples of it.
    sizes = [(1, 1, 1), (32, 32, 1), (33, 31, 2), (7, 70, 3), (64, 40, 5)]

    for arch in archs, T in (Float32, Float64, ComplexF32, ComplexF64), sz in sizes
        @testset "batched_transpose! [$(typeof(arch)), $T, $sz]" begin
            A_host = rand(Xoshiro(1), T, sz...)
            A = on_architecture(arch, A_host)
            B = on_architecture(arch, zeros(T, sz[2], sz[1], sz[3]))
            batched_transpose!(B, A)
            @test Array(B) == permutedims(A_host, (2, 1, 3))

            # Round trip through `permute_dimensions!`, as `apply_transform!` does
            permute_dimensions!(A, B, (2, 1, 3), arch)
            @test Array(A) == A_host
        end
    end

    for arch in archs
        A = on_architecture(arch, zeros(4, 5, 2))
        B = on_architecture(arch, zeros(4, 5, 2))
        @test_throws DimensionMismatch batched_transpose!(B, A)
    end
end
