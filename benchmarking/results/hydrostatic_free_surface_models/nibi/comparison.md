# Nibi: hydrostatic baseline versus Dagger

Each case records its execution adapter, version, source hash and options. Ratios require equivalent workload settings and timing contracts; adapter identity may differ. The CSV records the source of each measurement, including any retained reference.

Speedup = baseline seconds per step / Dagger seconds per step. Above 1 favors Dagger; the equal-time reference is 1. Fastest and median timings are the maximum rank statistic. Only completed, validated pairs with matching configurations have ratios.

Nsight timings are compared only against the matching profiled variant. Shared-machine activity can affect timings; these are paired runs, not exclusive-node measurements.

Raw study and execution logs: `/home/anditse/Oceananigans.jl/.runtime/benchmark_studies/nibi-weno-weak-2026-11-04/study/hydrostatic_free_surface_models/nibi`.

[Baseline records](baseline/plot.md) · [Dagger records](dagger/plot.md) · [All outcomes as CSV](comparison.csv)

## gpu_weak_scaling_weno1

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 1440x720x200 / 1x1x1 | PENDING | MISSING | — | — |
| 2_ranks | 2880x720x200 / 2x1x1 | PENDING | MISSING | — | — |
| 4_ranks | 2880x1440x200 / 2x2x1 | PENDING | MISSING | — | — |
| 8_ranks | 5760x1440x200 / 4x2x1 | PENDING | MISSING | — | — |
| 16_ranks | 5760x2880x200 / 4x4x1 | PENDING | MISSING | — | — |
| 32_ranks | 11520x2880x200 / 8x4x1 | PENDING | MISSING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

2_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

4_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

8_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

16_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

32_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

## gpu_weak_scaling_weno9

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 1440x720x200 / 1x1x1 | PENDING | MISSING | — | — |
| 2_ranks | 2880x720x200 / 2x1x1 | PENDING | MISSING | — | — |
| 4_ranks | 2880x1440x200 / 2x2x1 | PENDING | MISSING | — | — |
| 8_ranks | 5760x1440x200 / 4x2x1 | PENDING | MISSING | — | — |
| 16_ranks | 5760x2880x200 / 4x4x1 | PENDING | MISSING | — | — |
| 32_ranks | 11520x2880x200 / 8x4x1 | PENDING | MISSING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

2_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

4_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

8_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

16_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

32_ranks: baseline: (Dependency); estimated start N/A (scheduler timezone); dagger:

