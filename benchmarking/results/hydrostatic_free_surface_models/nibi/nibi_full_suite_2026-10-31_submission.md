# Nibi HydrostaticFreeSurfaceModel full-suite submission, October 31, 2026

Both baseline and Dagger were submitted through the unchanged shared entry point. The full study contains 120 cases across both models; this model contributes 60. All 142 study jobs (114 GPU allocations and 28 reporting jobs) were pending when checked. Queue wait and finish times are unknown.

Study: `/home/anditse/Oceananigans.jl/.runtime/benchmark_studies/nibi-full-2026-10-31-julia110`. Captured source revision: `c3dc91a545e607724e128d1a2c9e10b26157b84c`. Julia 1.10.10, Dagger 0.22.7; account `def-fpoulin`.

Each rank requests one H100 and eight host CPU cores, with one Julia computation thread. Individual allocations have a 30-minute limit; the hydrostatic four-partition groups have a 60-minute limit. Requested nodes appear below; actual node and GPU placement will be recorded by the workers.

LatitudeLongitudeGrid, Float64, no bathymetry, Δt = 60 simulated seconds, two warmup steps, five ten-step timing windows. Baseline/Dagger workload settings and seeds match. Only completed validated measurements may enter performance comparisons. The worker records retained free-surface substeps, model validation, actual affinity, finite fields and MPI/CUDA checks.

Preflight: 83 Python tests and eight Julia adapter assertions passed. Environment job 25659311 completed in 51 seconds. The earlier Julia 1.12 preflight attempts are retained as failed/cancelled setup evidence, not benchmark measurements. Singleton MPI finalization emitted PMIX warnings despite exit zero; distributed GPU worker validation remains required.

All 31 superseded jobs were cancelled and archived; see `archive/2026-10-31-retired_jobs/retired_jobs_manifest.json`. The adjacent submission JSON records closed preflight evidence, archive checksums, commands and all case/job mappings.

| Series / case | Global resolution | MPI partition | Local resolution / rank | GPUs | Requested nodes | Baseline job | Dagger job |
|---|---|---|---|---:|---:|---|---|
| gpu_resolution / default | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 25660748 | 25660799 |
| gpu_resolution / fine | 720 × 360 × 100 | 1 × 1 × 1 | 720 × 360 × 100 | 1 | 1 | 25660749 | 25660800 |
| gpu_resolution / super_fine | 1440 × 720 × 200 | 1 × 1 × 1 | 1440 × 720 × 200 | 1 | 1 | 25660750 | 25660801 |
| gpu_scaling_default / 1_ranks | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 25660754 | 25660803 |
| gpu_scaling_default / 2_ranks | 360 × 180 × 50 | 2 × 1 × 1 | 180 × 180 × 50 | 2 | 1 | 25660755 | 25660808 |
| gpu_scaling_default / 4_ranks | 360 × 180 × 50 | 2 × 2 × 1 | 180 × 90 × 50 | 4 | 1 | 25660756 | 25660809 |
| gpu_scaling_default / 8_ranks | 360 × 180 × 50 | 4 × 2 × 1 | 90 × 90 × 50 | 8 | 1 | 25660758 | 25660810 |
| gpu_scaling_default / 16_ranks | 360 × 180 × 50 | 4 × 4 × 1 | 90 × 45 × 50 | 16 | 2 | 25660759 | 25660811 |
| gpu_scaling_fine / 1_ranks | 720 × 360 × 100 | 1 × 1 × 1 | 720 × 360 × 100 | 1 | 1 | 25660761 | 25660814 |
| gpu_scaling_fine / 2_ranks | 720 × 360 × 100 | 2 × 1 × 1 | 360 × 360 × 100 | 2 | 1 | 25660762 | 25660815 |
| gpu_scaling_fine / 4_ranks | 720 × 360 × 100 | 2 × 2 × 1 | 360 × 180 × 100 | 4 | 1 | 25660763 | 25660816 |
| gpu_scaling_fine / 8_ranks | 720 × 360 × 100 | 4 × 2 × 1 | 180 × 180 × 100 | 8 | 1 | 25660764 | 25660817 |
| gpu_scaling_fine / 16_ranks | 720 × 360 × 100 | 4 × 4 × 1 | 180 × 90 × 100 | 16 | 2 | 25660765 | 25660818 |
| gpu_nsight_scaling_default / 1_ranks | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 25660767 | 25660820 |
| gpu_nsight_scaling_default / 2_ranks | 360 × 180 × 50 | 2 × 1 × 1 | 180 × 180 × 50 | 2 | 1 | 25660771 | 25660821 |
| gpu_nsight_scaling_default / 4_ranks | 360 × 180 × 50 | 2 × 2 × 1 | 180 × 90 × 50 | 4 | 1 | 25660773 | 25660825 |
| gpu_nsight_scaling_default / 8_ranks | 360 × 180 × 50 | 4 × 2 × 1 | 90 × 90 × 50 | 8 | 1 | 25660774 | 25660826 |
| gpu_nsight_scaling_default / 16_ranks | 360 × 180 × 50 | 4 × 4 × 1 | 90 × 45 × 50 | 16 | 2 | 25660775 | 25660827 |
| gpu_nsight_scaling_fine / 1_ranks | 720 × 360 × 100 | 1 × 1 × 1 | 720 × 360 × 100 | 1 | 1 | 25660783 | 25660829 |
| gpu_nsight_scaling_fine / 2_ranks | 720 × 360 × 100 | 2 × 1 × 1 | 360 × 360 × 100 | 2 | 1 | 25660785 | 25660830 |
| gpu_nsight_scaling_fine / 4_ranks | 720 × 360 × 100 | 2 × 2 × 1 | 360 × 180 × 100 | 4 | 1 | 25660786 | 25660831 |
| gpu_nsight_scaling_fine / 8_ranks | 720 × 360 × 100 | 4 × 2 × 1 | 180 × 180 × 100 | 8 | 1 | 25660787 | 25660832 |
| gpu_nsight_scaling_fine / 16_ranks | 720 × 360 × 100 | 4 × 4 × 1 | 180 × 90 × 100 | 16 | 2 | 25660788 | 25660833 |
| gpu_partition_fine / 16x1x1 | 720 × 360 × 100 | 16 × 1 × 1 | 45 × 360 × 100 | 16 | 2 | 25660793 | 25660836 |
| gpu_partition_fine / 8x2x1 | 720 × 360 × 100 | 8 × 2 × 1 | 90 × 180 × 100 | 16 | 2 | 25660793 | 25660836 |
| gpu_partition_fine / 4x4x1 | 720 × 360 × 100 | 4 × 4 × 1 | 180 × 90 × 100 | 16 | 2 | 25660793 | 25660836 |
| gpu_partition_fine / 2x8x1 | 720 × 360 × 100 | 2 × 8 × 1 | 360 × 45 × 100 | 16 | 2 | 25660793 | 25660836 |
| gpu_weak_scaling / 1_ranks | 360 × 180 × 50 | 1 × 1 × 1 | 360 × 180 × 50 | 1 | 1 | 25660795 | 25660838 |
| gpu_weak_scaling / 4_ranks | 720 × 360 × 100 | 2 × 2 × 1 | 360 × 180 × 100 | 4 | 1 | 25660796 | 25660843 |
| gpu_weak_scaling / 16_ranks | 1440 × 720 × 200 | 4 × 4 × 1 | 360 × 180 × 200 | 16 | 2 | 25660797 | 25660845 |
