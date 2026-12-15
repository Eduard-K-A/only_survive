# Speedster animation review — 2026-12-15

Set: art_src/speedster/anim/ (run 6 @14, hit 2 @12, death 6 @10), from the darkened approved reference
(art_src/speedster/ref_speedster_dark.png, body ~72, skull untouched, +2 px outline) and the quadruped rig
tools/art/rigs/speedster.json, rendered by tools/art/animate_ref.py.

## asset-inspector (D-072, D-075)
- Rig: FIX (too dark, pivots on cut edges, ear sliced, tail ink strip) -> fixed.
- Frames round 1: FIX (inpaint blobs, hard cuts, slivers, weak gallop, death not a collapse).
- Round 2: FIX (haunch fog, death hanging in air). Round 3: PASS run/hit, conditional death.
- Round 4 (jointed near legs, bending tail): PASS all clips.

## art-reviewer
- Round 1: FIX (rigid legs, rigid tail, ground bob, death residue/floating).
- Round 2: PASS for the developer, no blocking issues.

## Open polish (not blocking)
- Separate far and near legs in run frames 1-2.
- Repaint 1:1-only residues: hock smear, tail-root ink streak, withers wisp (death_04/05), jaw sliver (hit_00).
- Speed-streak smear on run frames 0/3; hard-edged hit flash (or runtime flash); runtime ground shadow.

## Developer
- Approved 2026-12-15 ("approved: speedster"). Not wired: the Speedster enemy needs GDD and balance first.
