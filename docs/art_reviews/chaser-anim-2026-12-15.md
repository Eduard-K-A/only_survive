# Chaser animation review — 2026-12-15

Set: art_src/chaser/anim/ (move 6 @10, hit 2 @12, death 6 @10) from the approved
art_src/reference/ref_chaser.png (as-is) and rig tools/art/rigs/chaser.json, rendered by
tools/art/animate_ref.py. Death frames 03-05 redrawn by Codex (gpt-6-sol, built-in image_gen,
D-073) and fitted by tools/art/fit_redraw.py (key, despill, scale, floor pin).

## asset-inspector (D-072, D-075)
- Round 1: FIX (cut residue, death a pose glitch). Round 2: FIX (death debris).
- Round 3: FIX close (neck shard, jaw smears, loincloth ghost). Head fringe fixed after.
- Round 4 (Codex redraws): FIX (magenta rim, edge clip, strong flash). Round 5: PASS.

## art-reviewer
- Round 1: FIX (head flash mismatch, death debris, loincloth band).
- Round 2: PASS for the developer.

## Open polish (not blocking)
- In-between frame from death_02 to death_03 (big step), or run death at 12 fps.
- Match redraw outline weight (~1.3x) to the rig frames.
- Rig residue visible only on light ground: hip wedge, toe tail, back-arm fringe.
- Pack frames by trimmed bounds with a feet pivot.

## Developer
- Approved 2026-12-15 ("approved: chaser").
