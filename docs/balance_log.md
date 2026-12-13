# Balance Log

Practice: BP-21. One variable family per entry.

| Date | Build | Change (family: from → to) | Why | Evidence before (sim/playtest) | Evidence after | Keep / revert |
|---|---|---|---|---|---|---|
| 2026-12-13 | sim baseline | none (baseline) | First simulator run, `make sim RUNS=200 SEED=1`, uncalibrated bot | Death wave median 2 (p10 2, p90 4; target 4–6); first level-up median 30.3 s (target 15–20); coins median 15 (target 60–120); upgrade pick rates 11–14% each | — | Calibrate bot against first graybox playtest before acting |
