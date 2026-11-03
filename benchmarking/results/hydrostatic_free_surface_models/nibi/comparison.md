# Nibi: hydrostatic baseline versus Dagger

Each case records its execution adapter, version, source hash and options. Ratios require equivalent workload settings and timing contracts; adapter identity may differ. The CSV records the source of each measurement, including any retained reference.

Speedup = baseline seconds per step / Dagger seconds per step. Above 1 favors Dagger; the equal-time reference is 1. Fastest and median timings are the maximum rank statistic. Only completed, validated pairs with matching configurations have ratios.

Nsight timings are compared only against the matching profiled variant. Shared-machine activity can affect timings; these are paired runs, not exclusive-node measurements.

Raw study and execution logs: `/home/anditse/Oceananigans.jl/.runtime/benchmark_studies/nibi-full-2026-11-03-resubmission/hydrostatic_free_surface_models/nibi`.

[Baseline records](baseline/plot.md) · [Dagger records](dagger/plot.md) · [All outcomes as CSV](comparison.csv)

Requested GPU weak-scaling sequence: 360 × 180 × 50 on 1 GPU(s); 720 × 360 × 100 on 4 GPU(s); 1440 × 720 × 200 on 16 GPU(s). Cells/GPU: 3,240,000, 6,480,000, 12,960,000. Efficiency uses a linear cell-count reference when work per GPU increases.

## gpu_resolution

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| default | 360x180x50 / 1x1x1 | PENDING | PENDING | — | — |
| fine | 720x360x100 / 1x1x1 | PENDING | PENDING | — | — |
| super_fine | 1440x720x200 / 1x1x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

default: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

fine: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

super_fine: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

## gpu_scaling_default

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 360x180x50 / 1x1x1 | PENDING | PENDING | — | — |
| 2_ranks | 360x180x50 / 2x1x1 | PENDING | PENDING | — | — |
| 4_ranks | 360x180x50 / 2x2x1 | PENDING | PENDING | — | — |
| 8_ranks | 360x180x50 / 4x2x1 | PENDING | PENDING | — | — |
| 16_ranks | 360x180x50 / 4x4x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

2_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

4_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

8_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

16_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

## gpu_scaling_fine

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 720x360x100 / 1x1x1 | PENDING | PENDING | — | — |
| 2_ranks | 720x360x100 / 2x1x1 | PENDING | PENDING | — | — |
| 4_ranks | 720x360x100 / 2x2x1 | PENDING | PENDING | — | — |
| 8_ranks | 720x360x100 / 4x2x1 | PENDING | PENDING | — | — |
| 16_ranks | 720x360x100 / 4x4x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

2_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

4_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

8_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

16_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

## gpu_nsight_scaling_default

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 360x180x50 / 1x1x1 | PENDING | PENDING | — | — |
| 2_ranks | 360x180x50 / 2x1x1 | PENDING | PENDING | — | — |
| 4_ranks | 360x180x50 / 2x2x1 | PENDING | PENDING | — | — |
| 8_ranks | 360x180x50 / 4x2x1 | PENDING | PENDING | — | — |
| 16_ranks | 360x180x50 / 4x4x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

2_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

4_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

8_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

16_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

## gpu_nsight_scaling_fine

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 720x360x100 / 1x1x1 | PENDING | PENDING | — | — |
| 2_ranks | 720x360x100 / 2x1x1 | PENDING | PENDING | — | — |
| 4_ranks | 720x360x100 / 2x2x1 | PENDING | PENDING | — | — |
| 8_ranks | 720x360x100 / 4x2x1 | PENDING | PENDING | — | — |
| 16_ranks | 720x360x100 / 4x4x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

2_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

4_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

8_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

16_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

## gpu_partition_fine

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 16x1x1 | 720x360x100 / 16x1x1 | PENDING | PENDING | — | — |
| 8x2x1 | 720x360x100 / 8x2x1 | PENDING | PENDING | — | — |
| 4x4x1 | 720x360x100 / 4x4x1 | PENDING | PENDING | — | — |
| 2x8x1 | 720x360x100 / 2x8x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

16x1x1: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

8x2x1: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

4x4x1: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

2x8x1: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

## gpu_weak_scaling

| Case | Resolution / partition | Baseline outcome | Dagger outcome | Median s/step baseline / Dagger | Speedup |
|---|---|---|---|---:|---:|
| 1_ranks | 360x180x50 / 1x1x1 | PENDING | PENDING | — | — |
| 4_ranks | 720x360x100 / 2x2x1 | PENDING | PENDING | — | — |
| 16_ranks | 1440x720x200 / 4x4x1 | PENDING | PENDING | — | — |

No completed, validated pair is available.

1_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

4_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

16_ranks: baseline: (Priority); estimated start N/A (scheduler timezone); dagger: (Priority); estimated start N/A (scheduler timezone)

