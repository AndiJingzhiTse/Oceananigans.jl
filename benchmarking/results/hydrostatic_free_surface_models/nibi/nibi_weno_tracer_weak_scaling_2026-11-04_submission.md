# Nibi WENO tracer weak-scaling submission, November 4, 2026

**Twelve production runs are queued; no new benchmark measurements have completed.** Two small two-GPU validation runs gate production through `afterok:26184254:26184269`. Four dependent reporting jobs refresh the validation and production studies. Failed dependencies cancel production rather than consume allocations.

The user selected HydrostaticFreeSurfaceModel, baseline only, a super_fine one-GPU starting grid, and WENO1/WENO9 tracer advection with default WENOVectorInvariant momentum. Each rank retains **1440 × 720 × 200 = 207,360,000 interior cells**. The user approved horizontal replacements for the initially requested vertical partitions at 8, 16 and 32 GPUs; this checkout does not communicate vertical halos.

All grids are LatitudeLongitudeGrid without bathymetry, Float64, CATKE, T/S and SplitRungeKutta3. Each requests 30 free-surface substeps with extended halos. The common longitude-spacing timestep rule is retained identically between tracer orders. Two warmup steps precede five windows of ten steps. Actual retained substeps, local grids, placement, CUDA-aware MPI, finite fields, device memory and materialized tracer schemes will be validated by workers and reports. WENO(order=1) materializes as equivalent first-order UpwindBiased.

Each production job requests **30 minutes**, one H100 and eight host cores per rank, account `def-fpoulin`, with no named-node constraint. Validation jobs request 15 minutes each on two GPUs, using 96 × 48 × 16 global grids and 2 × 1 × 1 partitions (48 × 48 × 16 per rank). The upper limits total 63 production GPU-hours plus one validation GPU-hour; allocations release when jobs finish. Reporting requests are one CPU, 4 GiB and 30 minutes each. These are resource limits, not runtime measurements.

| GPUs / ranks | Global resolution | MPI partition | Requested nodes | Δt (s) | WENO1 job | WENO9 job |
|---:|---|---|---:|---:|---|---|
| 1 | 1440 × 720 × 200 | 1 × 1 × 1 | 1 | 60 | 26184436 | 26184445 |
| 2 | 2880 × 720 × 200 | 2 × 1 × 1 | 1 | 30 | 26184438 | 26184446 |
| 4 | 2880 × 1440 × 200 | 2 × 2 × 1 | 1 | 30 | 26184439 | 26184447 |
| 8 | 5760 × 1440 × 200 | 4 × 2 × 1 | 1 | 15 | 26184440 | 26184448 |
| 16 | 5760 × 2880 × 200 | 4 × 4 × 1 | 2 | 15 | 26184441 | 26184449 |
| 32 | 11520 × 2880 × 200 | 8 × 4 × 1 | 4 | 7.5 | 26184442 | 26184450 |

Code revision: `bbb0a5ded9be36533aada024bdcdb4820b74ce16`. Julia 1.10.10. Production study: `/home/anditse/Oceananigans.jl/.runtime/benchmark_studies/nibi-weno-weak-2026-11-04/study`. Validation study: `/home/anditse/Oceananigans.jl/.runtime/benchmark_studies/nibi-weno-weak-2026-11-04/preflight`.

Validation before submission: **87 Python controller tests passed** with Nibi reporting modules loaded; four focused tests also passed after configuring project-local Matplotlib storage. Generated shell syntax and matching WENO numerical settings passed checks. Slurm `--test-only` accepted the one-GPU and four-node/32-GPU requests. GPU execution remains pending; there is no completed timing, measured memory or application scaling limit to report. The initial test attempt failed solely because the default Python environment lacked Matplotlib; that closed log is retained separately.

Temporary storage and MPI socket aliases resolve inside the checkout. Matplotlib uses `.runtime/nibi_weak_weno/matplotlib`. The worker snapshots and Julia environment manifests retain exact source and package provenance. Completed validation timings publish only into the isolated `.runtime/` validation result tree. Completed production measurements publish into `baseline/gpu_weak_scaling_weno1/` and `baseline/gpu_weak_scaling_weno9/`; pending or failed cases do not enter performance plots. Efficiency uses each tracer series' own measured one-GPU baseline, with ideal constant time and 100% efficiency references.

## Older queued study and scheduler diagnosis

The earlier November 3 study had 142 pending jobs (114 GPU allocations and 28 reporting jobs). It was retained with the same job IDs and submission timestamps. All 28 captured executable/configuration snapshots and the shared Julia environment were verified unchanged; live library and imported model helpers were unchanged. Its manifest now records the updated benchmark-controller/server source fingerprints and the prior fingerprints in a maintenance history. Original frozen executable checks remain active.

**The temporary maintenance hold reset the older jobs' accrued-age factor.** Release made the jobs eligible again, but did not preserve age as expected. A past `EligibleTime` update on job 26073497 did not restore accrued age. This consequence was reported to the user and remains unresolved; no manual Priority/Nice adjustment or cancellation was performed. The adjacent JSON retains the hold/release commands, before/after queues, source checks, the attempted correction and scheduler priority evidence.

The initial scheduler inspection showed 210 of 224 full H100s on working nodes allocated, with remaining GPUs scattered on planned nodes; g11 was down for image testing. The same `ReqNodeNotAvail, UnavailableNodes:g11,u3` reason appeared broadly, and u3 is an AMD node, so that message alone does not establish the full cause of H100 waiting. The scheduler also limits backfill consideration to ten jobs per user per cycle. The earlier October 31 batch had been cancelled and resubmitted on November 3, resetting its earlier queue age. Start estimates are tentative.

[Full submission and maintenance evidence](nibi_weno_tracer_weak_scaling_2026-11-04_submission.json) · [Closed controller logs and environment snapshots](run_records/nibi_weno_weak_2026-11-04_submission/) · [Workload plan](../../../server/nibi/nibi_weno_tracer_weak_scaling.md)
