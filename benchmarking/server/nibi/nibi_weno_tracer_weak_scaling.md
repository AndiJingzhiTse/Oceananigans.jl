# Nibi WENO tracer weak-scaling study

This user-requested study supplements the standard server plan. Use
[weak_weno_config.json](weak_weno_config.json) and
[weak_weno_series.json](weak_weno_series.json) with the shared controller.
The requested execution is HydrostaticFreeSurfaceModel, baseline only.
WENO1 and WENO9 apply to T/S tracer advection; momentum retains
WENOVectorInvariantDefault. `WENO(order=1)` constructs the equivalent
first-order UpwindBiased scheme, which is recorded in actual model metadata.

Each GPU retains **1440 × 720 × 200 = 207,360,000 interior cells**.
These are constant-cell weak-scaling series, unlike the standard increasing-load
default/fine/super_fine sequence. The user approved horizontal replacements for
the original 8/16/32-GPU partitions because vertical halo communication is not
supported by this model. The replacements preserve total cell counts.

| GPUs / MPI ranks | Global resolution | Partition | Requested nodes | Δt (s) |
|---:|---|---|---:|---:|
| 1 | 1440 × 720 × 200 | 1 × 1 × 1 | 1 | 60 |
| 2 | 2880 × 720 × 200 | 2 × 1 × 1 | 1 | 30 |
| 4 | 2880 × 1440 × 200 | 2 × 2 × 1 | 1 | 30 |
| 8 | 5760 × 1440 × 200 | 4 × 2 × 1 | 1 | 15 |
| 16 | 5760 × 2880 × 200 | 4 × 4 × 1 | 2 | 15 |
| 32 | 11520 × 2880 × 200 | 8 × 4 × 1 | 4 | 7.5 |

Every grid is LatitudeLongitudeGrid without bathymetry, with Float64, CATKE,
T/S, SplitRungeKutta3, 30 requested free-surface substeps and extended GPU halos.
The existing timestep rule reduces Δt with longitude refinement; both tracer
series use the same per-case Δt. Two untimed steps precede five windows of ten
steps. Actual retained substeps, distinct GPU placement, CUDA-aware MPI ring
communication, finite fields and actual tracer schemes must pass validation.

Each production allocation requests **30 minutes**, one H100 and eight host
cores per rank under `def-fpoulin`. This budget includes compilation and
validation; historical smaller Nibi hydrostatic cases completed in 4–9 minutes.
It is not a measured runtime for these larger cases. A small two-GPU validation
allocation can gate production submissions with an `afterok` dependency.
Do not shorten a running allocation or assume unfinished cases are timings.

Set project-local temporary storage as described in the
[benchmark guide](../../benchmarking_guide.md), then plan before execution:

```bash
python3 benchmarking/scripts/benchmark_suite.py \
  --study .runtime/benchmark_studies/nibi-weno-weak-2026-11-04/study \
  --config benchmarking/server/nibi/weak_weno_config.json \
  --models hydrostatic --modes baseline --plan
```

Results publish separately under the Nibi hydrostatic baseline folder as
`gpu_weak_scaling_weno1/` and `gpu_weak_scaling_weno9/`. Efficiency is each series'
measured one-GPU time divided by its measured multi-GPU time, with a 100% ideal
reference and an ideal constant-time line. Failed runs retain execution evidence
and do not replace accepted results. The 32-GPU upper bound is explicit.
