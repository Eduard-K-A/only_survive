# Stress capture — emulator, 2026-12-14

Device: Android emulator Pixel_10a (API 36) on an Apple M4 Pro. **Vulkan runs in software**
(Goldfish GFXStream → llvmpipe), so drawing is far slower than on a real phone. Use these
numbers for before/after only, never as the budget (D-063: phone sign-off pending).

Scenario: debug **Stress 60s** (`PerfStress`): god mode, enemy pool kept at the live cap (150),
pickups kept at the cap (300), wave 1–2, hero standing still. Overlay + `PERF` log line.

| Build | FPS | Frame p50 / p95 / p99 (ms) | Process / physics (ms) | Draw calls | Objects |
|---|---|---|---|---|---|
| Before (one node draw per enemy / projectile, per-shape pickup draws) | **2** | 16.8 / 142 / 145 | 72 / 71 | 510 | 3,073 |
| After `ShapeBatch` (one MultiMesh each for enemies, projectiles, pickups) | **60** | 16.7 / 17.4 / 33.3 | 17 / 1.3 | 65 | 3,131 |

Headless (macOS, no rendering, `tests/integration/test_perf_stress.gd`): game logic at full
stress costs ~0.15 ms per physics step and ~0.8 ms physics frame time, before and after.

## Reading
- The drop was rendering-bound: ~500 separate canvas draws (one per enemy and per pickup
  shape). Batching them removed ~445 draw calls and restored 60 FPS on the emulator.
- Game logic (movement, targeting, magnet, spawning) is cheap at the current caps, so the
  plan's grid / enemies-as-data steps are not needed for the current caps. They come back
  if the phone profile shows CPU-bound frames or the caps are raised (plan 7.2, stop rule).
- Remaining 65 draws: arena floor, 40 biome props (one draw each), HUD and debug overlay.
- Props batched too (one `ShapeBatch`, filled once per wave): a normal wave with the overlay
  open now takes 30 draw calls, and 42 under stress with the level-up cards on screen.
- p99 33 ms in "after" includes the level-up overlay that was open for part of the capture.
