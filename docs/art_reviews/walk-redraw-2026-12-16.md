# Walk redraw: Tank and Elite (2026-12-16)

Developer: the old walks looked static, "not walking but drifting". Both walk cycles (6 frames)
were redrawn with Codex gpt-6-sol image_gen (D-081) as real stepping cycles: contact, down,
passing, then the other leg. Raws in `art_src/<name>/redraw/walk/`.

Fitting: tone-matched to the original walk value; torso anchored on a fixed canvas x
(`fit_redraw.fit` gained `centre_x`); tank eyes recoloured to the approved green and its cracks
matched to the hit clip; elite violet eye/gem restored and the attack's rim/value pass applied.
Frames that broke the cycle were redrawn again from their mirror frame (tank 00, 04, 05; elite
01, 05); the elite's second step was levelled by scale.

- Inspector (Codex): FIX (planted foot, drift, loop seam, tone), addressed.
- Reviewer round 1: FIX (uneven bob, tank 00 crouch, tank 05 kick, elite cape/spear boil).
- Reviewer round 2: Tank PASS with notes; Elite FIX (bob 45 px uneven, fixed by scale to
  517/528/431 | 517/521/434; frame 01 helmet turns a little more than 00, open as polish).
- Notes for the game: check both against their move speed for foot skating. Re-export
  `assets/enemies/{tank,elite}` after approval.

## Dramatic pass (developer: "more dramatic, and strong")
Codex redrew both cycles again with exaggerated keys. Tank: juggernaut stomp (huge stride, hard
lean, crash-down impact, high knee). Elite first came out as a deep fencing stance that read as
its own lunge; on the developer's word ("more upright") Codex redrew it as an upright heavy war
march, spear near vertical, cape hanging. Mirror steps share one height; bob held to ±5-10 %.
A pinned loop now trims canvas overflow instead of shifting (`fit_redraw`).

- Reviewer round 1: FIX (size pops, elite reads as the lunge, edge clipping).
- Reviewer round 2: Elite PASS with notes (feet partly hidden by the cape, frame 01 spear could
  drop 15-25 px); Tank FIX small: step widths differ (1402 vs 1258 px, reads as a slight
  lumber, accepted) and frame 01 edge clip (fixed by moving the pin 25 px left).

Status: approved by the developer on 2026-12-16 ("approved: walks").

## Tank short-step pass (developer: "make the steps smaller, it looks like a lunge")
Codex redrew the six tank frames as a heavy plod: short steps under the body, upright torso,
shield and fist close. Frames 00/01 were then redrawn from 03/04 with only the legs swapped, so
both steps match (widths 979/977, 936/930); frame 04 re-toned to frame 03.

- Reviewer round 1: FIX (one step still lunge-wide, shield shape changes, frame 04 warmer).
- Reviewer round 2: PASS with notes (frame 01 shield slightly lighter/left; 02/05 differ 32 px
  in width; fist swing small, acceptable for a common enemy).

Status: superseded by the golem pass below.

## Tank golem pass (developer: "not stiff, more like an earth golem", references online)
Heavy-walk principles from general animation guides (Animation Mentor, Tom Jones walk anatomy,
Animation Apprentice heavy walk): motion led by the hips, weight shift as the main beat, flat
planted foot with the body sinking, arms and head trailing (overlap, drag). Codex drew the whole
cycle as one 3x2 sheet (`art_src/tank/redraw/walk/golem_sheet_raw.png`) so the body stays the same
in every frame: rolling shoulders, side-to-side sway, torso twist, loose lagging arms, short steps.

- Reviewer: PASS with notes (frame 01 shield slightly larger; down frames 01/04 differ 22 px at
  source, about 2 px in game; fist swing snaps once per loop from 05 to 00).

Status: approved by the developer on 2026-12-16 ("approved: tank walk").
