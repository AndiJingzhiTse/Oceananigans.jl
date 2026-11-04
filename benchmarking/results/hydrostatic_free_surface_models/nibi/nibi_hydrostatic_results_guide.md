# Nibi: hydrostatic_free_surface_models

[Current server plan](../../../server/nibi/nibi_gpu_benchmarks.md) · [Workload definition](../../../server/nibi/series.json)

- [Baseline](baseline/nibi_hydrostatic_baseline_records.md): direct execution of the server workloads.
- [Dagger](dagger/nibi_hydrostatic_dagger_records.md): the same model, workloads and numerical settings with Dagger.
- `comparison.md`, `comparison.csv`, `comparisons/`: generated matched comparisons inside this model/server folder.
- [November 4 WENO1/WENO9 tracer weak-scaling submission](nibi_weno_tracer_weak_scaling_2026-11-04_submission.md): hydrostatic baseline, fixed cells per GPU, 1–32 GPUs; queued execution records and scheduler maintenance evidence.

This reorganization runs no new benchmarks. The shared workflow uses a replaceable Dagger adapter.
Existing records, including any comparisons already present, retain their original
series, dates, wrapper method and provenance. They are not certified as completed
measurements of the new plan. Historical root-level series and their `plot.md`
remain at their original paths. No timings were copied or invented for this layout.

Compare baseline and Dagger only for equivalent configurations within this model
and server. Speedup = baseline time / Dagger time; equal time = 1. Missing, failed
or incompatible cases have no ratio. Profiled and unprofiled timings stay separate.
