# Elite knight animation review — 2026-12-15

Set: art_src/elite/anim/ (walk 6 @10, telegraph 4 @7 = 0.57 s wind-up, attack 4 @12 = 0.33 s lunge,
hit 2 @12, death 8 @10), from the approved reference art_src/reference/ref_elite.png (used as-is)
and the cut-out rig tools/art/rigs/elite.json (elite_poses in tools/art/animate_ref.py). D-078.
Walk exports as "move". Sprites face right; the lunge aims screen-right (flip_h for left).
The purple telegraph flare and the ground glow are runtime VFX; nothing glows in the frames.

Tool change: the rig opt-in `keep_purple` keeps purple accents (eyes, chest gem, inner rim) that the
shared blue-speck filter would otherwise drop. Other rigs are unchanged.

## asset-inspector
- Round 1: FAIL. Eye/gem purple lost (filter), death clipped at x=0, telegraph 02/03 too close, weak hit.
- Round 2: PASS WITH OPEN ITEMS. Purple kept, floor pin 1358-1361 on all 24 frames, no clipping.

## art-reviewer
- Round 1: REVISE (telegraph did not read as danger at 0.5 scale).
- Round 2: APPROVE WITH OPEN ITEMS. Telegraph (tip cocked back-left) and attack (level spear
  screen-right) now read as two distinct silhouettes. Walk and hit good.

## Open items (hand redraw on the developer's Mac, fit with fit_redraw.py)
1. Attack 00-02: pennant crosses chest and face at impact; trail it behind the shaft.
2. Telegraph 03 → attack 00: no smear; add a stretched spear or smear on attack 00.
3. Cape smudge band (and small pale fleck) where the spear shaft was cut out of the cape; all clips.
4. Death 01-03 un-eased drop; 04-07 seam slivers, 05-07 near-static hold, spear 1.4-1.5x body width
   (target ≤1.3x or fade out). Death is a squash-slump, a redraw should make it a real collapse.
5. Optional: lift telegraph 03 tip 10-15° more for extra coil.

## Redraw (attack 00-02, death 03-07)

Redrawn with Codex (gpt-6-sol image generation, ref_elite + previous frame, magenta key),
fitted by tools/art/fit_redraw.py via the elite rig `redraw` entries, tone-matched to the rig
frames' median grey. Attack 00-02 lunge to the LEFT like telegraph_03 (rig `faces`: telegraph
and attack left, walk/hit/death right); 00 stretch, 01 contact, 02 half-crouched recovery.
Violet eye and gem restored on the strike; tools/art/elite_rim_pass.py adds the inner violet
rim and matches the value of 00-03 (run it after any re-render). Death 03 knees buckle with
dimmed purple, 04 kneel, 05 topple, 06-07 face down under the cape, head left, purple gone,
spear about body width.

- Inspector: FIX round 1 (purple lost, death 06/07 head flip, fringe), all fixed.
- Reviewer: round 1 FIX (facing flip, purple), round 2 FIX (attack_02 style/scale, rim),
  round 3 PASS with notes.
- Notes for wiring: hold attack_01 for 2 ticks; check the lunge hitbox against the spear tip;
  start the corpse fade quickly. Optional: trim the frame-01 cloak 15-20 %.
- Open: telegraph_03 cut-out seam on the cape (rig frame), paint out in Krita.

Status: approved by the developer on 2026-12-16 ("approved: elite"). Not wired into the game yet.
