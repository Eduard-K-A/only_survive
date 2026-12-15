# Asset Ledger

Practice: BP-52. One row per asset (or animation set). Required for licence review and store questionnaires.
Status: planned · sketch · wip · review · done · cut. AI use: none · reference-only · placeholder · reworked (describe) · generated (tool + model + date, D-064).

| ID | File / set | Type | States / frames | Size (src) | Phase | Status | Author | Licence | Source | AI use |
|---|---|---|---|---|---|---|---|---|---|---|
| A-001 | chr_hero_* | character | idle, run, hit, death | 256 px | P1 | planned | Image agent + Claude | own (check tool terms) | tbd | generated |
| A-002 | enm_chaser_* | enemy | move, hit, death | 256 px | P1 | planned | Image agent + Claude | own (check tool terms) | tbd | generated |
| A-003 | enm_runner_* | enemy | move, hit, death | 256 px | P1 | planned | Image agent + Claude | own (check tool terms) | tbd | generated |
| A-004 | pck_xp_s/m/l, pck_coin | pickup | pulse | 128 px | P1 | planned | Image agent + Claude | own (check tool terms) | tbd | generated |
| A-005 | bio_jungle_a_* | environment | ground + 4 props | 512 px tile | P1 | planned | Image agent + Claude | own (check tool terms) | tbd | generated |
| A-006 | ui_bar_hp/xp, ui_joystick, ui_card_upgrade | ui | — | 1080 ref | P1 | planned | Image agent + Claude | own (check tool terms) | Figma | generated |

Full inventory: docs/plans/P1-art-and-animation.md §4 (art bible D-066). Reference boards in docs/art_refs/ are AI-generated inspiration (developer supplied), not shipped.
| A-000 | docs/art_tests/style_test_*_v1/v2 | style test | stills | 1376×768, 768×1376 | P1 | done (approved v2) | Figma generate_image + Claude | own (check Figma AI terms) | Figma | generated: gemini-3.1-flash-image, 2026-12-15 |
| A-010 | art_src/reference/ref_{hero,speedster,chaser,runner,tank,elite,boss}.png | character references | stills | 1024² raw, trimmed cutouts | P1 | done (review PASS v2) | Figma generate_image + Claude (cutout) | own (check Figma AI terms) | Figma | generated: gemini-3.1-flash-image, 2026-12-15; 10 generations (7 + 3 redraws) |
| A-011 | art_src/hero/chr_hero_parts_raw.png, art_src/hero/parts/chr_hero_*.png | hero rig parts | 11 parts | 1536x1024 sheet, trimmed parts | P1 | in progress (fit test) | Codex image_gen + Claude (split_parts.py) | own (check OpenAI terms) | - | generated: Codex built-in image_gen, 2026-12-15; 8 generations (parts, redraws: 5-part, cloak, arm x4, 7-part) |
| A-012 | art_src/hero/anim/chr_hero_{idle,run,attack,hit,death,hub_idle}_*.png | hero animations | 38 frames | 1091x1286 | P1 | approved 2026-12-15 | Claude (animate_ref.py) from approved ref_hero | own | - | animated from ref_hero.png (Figma gemini-3.1-flash-image), no new generation |
| A-013 | assets/characters/hero/chr_hero_*.png, resources/heroes/hero_frames.tres | hero animations, game size | 38 frames | 295x300 (drawn at 0.5) | P1 | approved 2026-12-15 (A-012) | Claude (tools/art/export_frames.py) from A-012 | own | - | shared crop for all clips |
| A-014 | art_src/speedster/ref_speedster_dark.png, art_src/speedster/anim/enm_speedster_*.png | speedster reference darkened one step, run/hit/death animations | 14 frames | 1219x1129 | P1 | approved 2026-12-15 | Claude (tools/art/animate_ref.py, rig speedster.json) from approved ref_speedster | own | - | review: docs/art_reviews/speedster-anim-2026-12-15.md |
| A-015 | art_src/chaser/anim/enm_chaser_*.png, art_src/chaser/redraw/*_raw.png | chaser move/hit/death animations | 14 frames | 1465x1454 | P1 | approved 2026-12-15 | Claude (tools/art/animate_ref.py, rig chaser.json) + Codex built-in image_gen (gpt-6-sol) for death 03-05 | own | - | review: docs/art_reviews/chaser-anim-2026-12-15.md |
| A-016 | assets/enemies/chaser/enm_chaser_*.png, resources/enemies/frames/chaser_frames.tres | chaser animations, game size | 14 frames | 311x231 (drawn at 0.5) | P1 | approved 2026-12-15 (A-015) | Claude (tools/art/export_frames.py) from A-015 | own | - | shared crop for all clips |
| A-017 | art_src/runner/anim/enm_runner_*.png | runner run/hit/death animations | 16 frames | 1487x1404 | P1 | approved 2026-12-15 | Claude (tools/art/animate_ref.py, rig runner.json) from approved ref_runner | own | - | animated from ref_runner.png (Figma gemini-3.1-flash-image), no new generation; review: docs/art_reviews/runner-anim-2026-12-15.md |
| A-018 | assets/enemies/runner/enm_runner_*.png, resources/enemies/frames/runner_frames.tres | runner animations, game size | 16 frames | 297x209 (drawn at 0.5) | P1 | approved 2026-12-15 (A-017) | Claude (tools/art/export_frames.py) from A-017 | own | - | run clip exported as "move" |
| A-019 | art_src/tank/anim/enm_tank_*.png | tank walk/hit/death animations | 17 frames | 1560x1483 | P1 | approved 2026-12-15 | Claude (tools/art/animate_ref.py, rig tank.json) from approved ref_tank | own | - | animated from ref_tank.png, no new generation; walk exported as "move"; death 05-07 open for redraw; review: docs/art_reviews/tank-anim-2026-12-15.md |
| A-020 | assets/enemies/tank/enm_tank_*.png, resources/enemies/frames/tank_frames.tres | tank animations, game size | 17 frames | 434x303 (drawn at 0.5) | P1 | approved 2026-12-15 (A-019) | Claude (tools/art/export_frames.py) from A-019 | own | - | walk clip exported as "move" |
