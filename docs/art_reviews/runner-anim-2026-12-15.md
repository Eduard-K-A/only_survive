# Runner animation review — 2026-12-15

Set: art_src/runner/anim/ (run 8 @12, hit 2 @12, death 6 @10), from the approved reference
art_src/reference/ref_runner.png (used as-is) and the cut-out rig tools/art/rigs/runner.json
(runner_poses in tools/art/animate_ref.py). Scarf trails the body by 2 run frames; all frames
pinned to one floor line (y=1090 on the 1487x1404 canvas).

## asset-inspector (D-072, D-075)
- Round 1: FIX (death only). Problems: grey inpaint blocks at the neck/chest, a black wedge spike above the torso, pale thigh shards. Run, hit, floor pin and seam passed.
- Round 2: PASS, after these fixes:
  - head and arm cuts now leave clean holes
  - the head polygon takes the skull outline
  - the leg hems are raised
- Round 3 (after the art-reviewer run/hit rework): FIX, because the skull clipped the right edge in death_04.
- Round 4: PASS. Death fits the canvas (right margin 59-72 px). Floor y=1090, with death_04/05 at 1091 (1 px). The run seam and the evened stride pass. Only optional residue polish remains.

## art-reviewer
- Round 1: FIX on two blocking items:
  - the run never swapped legs or arms
  - the hit was too weak
- Round 2: hit PASS; run FIX because the stride was uneven (it read as a limp).
- Round 3: PASS, ready for the developer.

## Open polish (not blocking)
- The scarf in death_04/05 hooks upward; it should lie flat on the ground.
- The bones land joined in a line; real scatter belongs in the VFX death-breakup pass.
- Cut residue for one Krita pass:
  - collar wedge and smudge under the skull (death, hit)
  - pale pelvis shard (death_02-05)
  - smear stubs at the scarf/shoulder junction and the hip (death, run_02-06)
  - specks of 1-10 px
- Optional:
  - 5-8° more far-leg reach on run_04
  - hit squash 0.12-0.15
  - a 2-3 px settle on death_05

## Developer
- Pending developer approval. Not wired into the game (D-065).

## Developer
- Approved 2026-12-15 ("approved: runner"). Ledger A-017.
