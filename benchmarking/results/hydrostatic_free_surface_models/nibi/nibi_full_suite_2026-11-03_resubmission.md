# Nibi HydrostaticFreeSurfaceModel benchmark resubmission, November 3, 2026

At the user’s request, all 141 remaining jobs from the October 31 study were cancelled: 113 GPU allocations and 28 reporting jobs. Slurm accounting confirms 141 CANCELLED jobs and one previously FAILED allocation; no old study job remains queued. No unrelated jobs were cancelled.

The unchanged shared controller resubmitted all four model/mode combinations in a fresh study: **120 cases, 114 GPU allocations, 28 reporting jobs**. This model contributes 60 cases (baseline and Dagger). Every numerical configuration and GPU submission argument matches its predecessor, apart from the new output paths. Requests use one H100 and eight host cores per rank, account `def-fpoulin`, and no named node or node exclusion.

Study: `/home/anditse/Oceananigans.jl/.runtime/benchmark_studies/nibi-full-2026-11-03-resubmission`. Captured revision: `0b068dc6c09375788b656ec6d2bc2762d5c131fa`. Julia 1.10.10; Dagger 0.22.7.

Validation: exact source fingerprints, all 120 workloads and all 114 resource requests match the original study; captured snapshots and generated shell syntax pass checks. Library, controller and server configuration files were unchanged. The prior environment preflight is documented in [the October 31 submission](nibi_full_suite_2026-10-31_submission.md); it was not rerun for this resubmission.

Queue snapshot at 2026-11-03T14:16:01.602544-05:00: 142 PENDING. 114 PENDING: (Priority); 28 PENDING: (Dependency). These are scheduler diagnostics, not a proven explanation of which resource blocks each H100 job. Start and completion times are unconfirmed.

The previous hydrostatic baseline default-grid 16-rank run (`25660759`) failed after 99 seconds: rank 15 on `g21` caught SIGBUS and Slurm terminated the other ranks. Its root cause remains unresolved; this is a retry with the same settings. The closed study and failed worker logs were preserved and the archive verified: `/home/anditse/Oceananigans.jl/.runtime/archives/nibi-full-2026-10-31-julia110-retired-2026-11-03.tar.gz` (2,889,598 bytes, SHA-256 `4f39129556dab2cf15d89d41c7ff47e93dea275eed56be59a8e1dcd8541b002f`, 1932 verified files). Original files remain available; the failed case also has a verified copy under `benchmarking/results/hydrostatic_free_surface_models/nibi/archive/2026-11-03-retired_study/run_records/16_ranks`. The adjacent JSON retains cancellation commands, accounting, environment snapshots, evidence checksums and every new case/job mapping.

These are queued execution records, not completed measurements. Workers must record actual placement, local grids, affinity, retained substeps, finite fields and MPI/CUDA validation. Only completed, validated timings enter comparisons; profiled timings remain separate. Temporary storage stays in the checkout with verified `~/.ocean-tmp` aliases; Nsight captures use the new study namespace under each mode/series/raw_profiles directory.

| Series / case | Global resolution | MPI partition | Local resolution / rank | GPUs | Requested nodes | Baseline job | Dagger job |
|---|---|---|---|---:|---:|---|---|
| gpu_resolution / default | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 26073497 | 26073545 |
| gpu_resolution / fine | 720 × 360 × 100 | 1 × 1 × 1 | 720 × 360 × 100 | 1 | 1 | 26073498 | 26073546 |
| gpu_resolution / super_fine | 1440 × 720 × 200 | 1 × 1 × 1 | 1440 × 720 × 200 | 1 | 1 | 26073499 | 26073547 |
| gpu_scaling_default / 1_ranks | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 26073502 | 26073550 |
| gpu_scaling_default / 2_ranks | 360 × 180 × 50 | 2 × 1 × 1 | 180 × 180 × 50 | 2 | 1 | 26073503 | 26073551 |
| gpu_scaling_default / 4_ranks | 360 × 180 × 50 | 2 × 2 × 1 | 180 × 90 × 50 | 4 | 1 | 26073504 | 26073552 |
| gpu_scaling_default / 8_ranks | 360 × 180 × 50 | 4 × 2 × 1 | 90 × 90 × 50 | 8 | 1 | 26073505 | 26073554 |
| gpu_scaling_default / 16_ranks | 360 × 180 × 50 | 4 × 4 × 1 | 90 × 45 × 50 | 16 | 2 | 26073506 | 26073555 |
| gpu_scaling_fine / 1_ranks | 720 × 360 × 100 | 1 × 1 × 1 | 720 × 360 × 100 | 1 | 1 | 26073509 | 26073558 |
| gpu_scaling_fine / 2_ranks | 720 × 360 × 100 | 2 × 1 × 1 | 360 × 360 × 100 | 2 | 1 | 26073510 | 26073559 |
| gpu_scaling_fine / 4_ranks | 720 × 360 × 100 | 2 × 2 × 1 | 360 × 180 × 100 | 4 | 1 | 26073511 | 26073560 |
| gpu_scaling_fine / 8_ranks | 720 × 360 × 100 | 4 × 2 × 1 | 180 × 180 × 100 | 8 | 1 | 26073513 | 26073561 |
| gpu_scaling_fine / 16_ranks | 720 × 360 × 100 | 4 × 4 × 1 | 180 × 90 × 100 | 16 | 2 | 26073514 | 26073562 |
| gpu_nsight_scaling_default / 1_ranks | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 26073517 | 26073564 |
| gpu_nsight_scaling_default / 2_ranks | 360 × 180 × 50 | 2 × 1 × 1 | 180 × 180 × 50 | 2 | 1 | 26073518 | 26073565 |
| gpu_nsight_scaling_default / 4_ranks | 360 × 180 × 50 | 2 × 2 × 1 | 180 × 90 × 50 | 4 | 1 | 26073519 | 26073567 |
| gpu_nsight_scaling_default / 8_ranks | 360 × 180 × 50 | 4 × 2 × 1 | 90 × 90 × 50 | 8 | 1 | 26073521 | 26073568 |
| gpu_nsight_scaling_default / 16_ranks | 360 × 180 × 50 | 4 × 4 × 1 | 90 × 45 × 50 | 16 | 2 | 26073523 | 26073570 |
| gpu_nsight_scaling_fine / 1_ranks | 720 × 360 × 100 | 1 × 1 × 1 | 720 × 360 × 100 | 1 | 1 | 26073527 | 26073573 |
| gpu_nsight_scaling_fine / 2_ranks | 720 × 360 × 100 | 2 × 1 × 1 | 360 × 360 × 100 | 2 | 1 | 26073528 | 26073574 |
| gpu_nsight_scaling_fine / 4_ranks | 720 × 360 × 100 | 2 × 2 × 1 | 360 × 180 × 100 | 4 | 1 | 26073529 | 26073575 |
| gpu_nsight_scaling_fine / 8_ranks | 720 × 360 × 100 | 4 × 2 × 1 | 180 × 180 × 100 | 8 | 1 | 26073531 | 26073577 |
| gpu_nsight_scaling_fine / 16_ranks | 720 × 360 × 100 | 4 × 4 × 1 | 180 × 90 × 100 | 16 | 2 | 26073532 | 26073578 |
| gpu_partition_fine / 16x1x1 | 720 × 360 × 100 | 16 × 1 × 1 | 45 × 360 × 100 | 16 | 2 | 26073536 | 26073581 |
| gpu_partition_fine / 8x2x1 | 720 × 360 × 100 | 8 × 2 × 1 | 90 × 180 × 100 | 16 | 2 | 26073536 | 26073581 |
| gpu_partition_fine / 4x4x1 | 720 × 360 × 100 | 4 × 4 × 1 | 180 × 90 × 100 | 16 | 2 | 26073536 | 26073581 |
| gpu_partition_fine / 2x8x1 | 720 × 360 × 100 | 2 × 8 × 1 | 360 × 45 × 100 | 16 | 2 | 26073536 | 26073581 |
| gpu_weak_scaling / 1_ranks | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 26073538 | 26073584 |
| gpu_weak_scaling / 4_ranks | 720 × 360 × 100 | 2 × 2 × 1 | 360 × 180 × 100 | 4 | 1 | 26073540 | 26073586 |
| gpu_weak_scaling / 16_ranks | 1440 × 720 × 200 | 4 × 4 × 1 | 360 × 180 × 200 | 16 | 2 | 26073542 | 26073587 |

All cases use LatitudeLongitudeGrid, Float64 and Δt = 60 simulated seconds; two warmup steps precede five timing windows of ten steps. Numerical settings, free-surface options, seeds and adapter provenance are stored per case in the adjacent JSON.
