# Nibi GPU benchmark plan

[Resource/software settings](config.json) · [Authoritative workloads](series.json) · [Shared instructions](../../benchmarking_guide.md)

This plan applies to both HydrostaticFreeSurfaceModel and NonhydrostaticModel,
with selectable baseline/Dagger combinations. The shared workflow uses the
configured local or Slurm backend and a replaceable Dagger execution adapter.
This folder contains inputs and documentation; measurements belong in results/.

The separate [WENO tracer weak-scaling study](nibi_weno_tracer_weak_scaling.md)
uses explicit user-requested 1/2/4/8/16/32-GPU cases, fixed cells per GPU, and
WENO1/WENO9 tracers. Its optional configuration leaves the standard plan below
unchanged.

| Series | Cases |
|---|---|
| `gpu_resolution` | One GPU: 360 × 180 × 50; 720 × 360 × 100; 1440 × 720 × 200 |
| `gpu_scaling_default` | 360 × 180 × 50; 1, 2, 4, 8, 16 GPUs |
| `gpu_scaling_fine` | 720 × 360 × 100; 1, 2, 4, 8, 16 GPUs |
| `gpu_nsight_scaling_default` | 360 × 180 × 50; 1, 2, 4, 8, 16 GPUs, profiled |
| `gpu_nsight_scaling_fine` | 720 × 360 × 100; 1, 2, 4, 8, 16 GPUs, profiled |
| `gpu_partition_fine` | 720 × 360 × 100; 16 × 1 × 1; 8 × 2 × 1; 4 × 4 × 1; 2 × 8 × 1 |
| `gpu_weak_scaling` | default / 1 GPU(s), partition 1 × 1 × 1; fine / 4 GPU(s), partition 2 × 2 × 1; super_fine / 16 GPU(s), partition 4 × 4 × 1 |

Default = 360 × 180 × 50; fine = 720 × 360 × 100;
super_fine = 1440 × 720 × 200. All grids use LatitudeLongitudeGrid.
Unspecified scaling partitions are balanced. No cases beyond the listed bounds
are appended. CPU benchmarks and ensembles are not selected.

Weak scaling doubles cells/GPU at each step: 3,240,000; 6,480,000; 12,960,000.
Use the documented linear cell-count reference, not constant-work weak efficiency.

The GPU count here is a study limit, independent of the larger configured
cluster capacity. Software/account settings are retained from the existing
configuration; review them before a future Slurm submission.

GPU allocations request 30 minutes per individual run and 60 minutes for grouped
cases. Completed historical Nibi hydrostatic GPU jobs took approximately 4–9
minutes, including startup; a multi-case partition allocation took 13 minutes
36 seconds. These limits include headroom for compilation, validation and
profiling. They are execution budgets, not measured nonhydrostatic runtimes;
revisit them using completed measurements if a case reaches its limit.

Both models request one H100 per MPI rank, including runs using fewer than eight
GPUs; small nonhydrostatic cases do not reserve an entire node. The shared Julia
environment is inside the Nibi checkout at `.runtime/nibi_dagger/environment`.
The configuration selects Julia 1.10.10 explicitly to match that environment's
manifest and cached packages, independently of the module script's Julia default.

On October 31, all 31 earlier queued Nibi jobs were cancelled before preparing
a fresh full study. The verified archive and scheduler records are indexed by
each model's `archive/2026-10-31-retired_jobs/retired_jobs_manifest.json`.
Historical measurements and original submission records retain their paths;
the cancelled studies must not be resumed.

The earlier paired study submitted on October 30 requested six hours per pair.
Its 20 pending allocations were shortened in place to 30 minutes for hydrostatic
pairs and 60 minutes for nonhydrostatic pairs. Each model's dated study retains
`time_limit_adjustment.json` with the scheduler evidence; original submission
commands remain unchanged as provenance.

- [hydrostatic_free_surface_models baseline, Dagger and comparisons](../../results/hydrostatic_free_surface_models/nibi/nibi_hydrostatic_results_guide.md)
- [non_hydrostatic_models baseline, Dagger and comparisons](../../results/non_hydrostatic_models/nibi/nibi_nonhydrostatic_results_guide.md)

Each model/server results folder contains `baseline/`, `dagger/` and generated
comparison reports when matched measurements exist. Existing root-level historical
series retain their original provenance; they are not new-plan measurements.
