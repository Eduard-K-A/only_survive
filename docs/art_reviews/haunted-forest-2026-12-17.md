# Haunted Forest kit — Stage A review (2026-12-17)

Status: **approved by developer for Stage B** (2026-12-17). The kit is exported and wired into the first playable biome. Phone density and scrolling checks remain open.

## Brief and provenance

- Source of truth: `docs/art_bible.md` §3 and §6; approved style anchor `docs/art_tests/style_test_screen_v2.png`.
- Image tool: Codex built-in `image_gen`, 2026-12-17. The prompt set requested a quiet charcoal-green ground, seven isolated edge props (tree, roots, mushrooms, lantern, ruin, stump, reeds), sparse transparent fog, and three portrait layout concepts (dense forest, forest ruins, poison swamp). Each generation used the approved screen as style reference; revisions used the prior generated image as edit target.
- Files: `art_src/haunted_forest/raw/` (raw sources, including v2 revisions) and `art_src/haunted_forest/layouts/` (A/B/C concepts).
- The first fog output was rejected for cyan/green artifacts and was not copied into this worktree.

## Inspection round 1

Codex asset inspector: **FIX** (`tools/art/inspect.sh`, all initial raw files). It found medium-value marks throughout the ground, a continuous fog frame with colored fringe, possible dark halos around roots/reeds/ruin, and mushrooms and lantern brighter than scenery should be. It could not verify exact alpha pixels, palette values, or an assembled phone-scale scene. Full output: `/private/tmp/forest_inspection.txt` (local temporary report).

Art reviewer: **FIX**. The three concepts keep the center quiet and distinguish A/B/C. It flagged unverified tile seams, fog frame, possible prop halos, bright mushrooms and arch, lack of final-size cutouts, and the absent crowd/phone gate.

## Revisions

- `bio_forest_ground_v2_raw.png`: substantially quieter arena texture. Seamless repetition remains to be proven.
- `bio_forest_ambient_fog_v2_raw.png`: sparse dark edge wisps replace the continuous green frame.
- v2 roots, reeds and ruin: requested removal of exterior dark haze and tighter contact shadows.
- v2 mushrooms and lantern: requested lower visual priority than pickups and hero effects.
- Tree and stump remained from round 1.

Art reviewer round 2: **FIX for production; suitable for developer concept review only**. The quieter ground, darker fog, and restrained lantern improved the set. The ground seam, broad padding/dark halos on roots/reeds/ruin, mushroom priority, exact assembled layouts, and crowd gate remain open.

## Final export and review

- `tools/art/export_forest.py` crops around strong alpha, removes low-alpha exterior haze, and exports seven props at no more than 128 or 256 px including padding. The quiet ground exports at 512×512. The revised fog exports at 1080×1920 with its alpha reduced to 20% of the generated source.
- `tools/art/preview_forest.py` assembles those exact exports into A/B/C layouts under `art_src/haunted_forest/previews/`. It also composites 150 existing animated enemy sprites, the hero, four XP mock diamonds and HUD bars over layout A. The still is `bio_forest_crowd_150.png`; the 6 fps, 10.000 s video is `bio_forest_crowd_150_10s.mp4`. These are offline readability previews, not Godot performance evidence.
- Read-only opposite-edge check on `bio_forest_ground_v2_raw.png`: mean absolute difference 1.08 RGB levels top-to-bottom and 0.74 left-to-right. The final 3×4 export tile grid (`bio_forest_tile_grid.png`) shows no obvious seam or repeated motif at preview scale.
- Art reviewer round 3: **PASS for Stage A developer art review, with follow-ups**. The exports are coherent, the A/B/C compositions use the reusable props, and the hero and blue XP remain visible in the 150-enemy still. Overlapping Chasers/Runners are expected at this density.
- Final Codex asset inspector: **PASS for Stage A developer concept review**. The 1080×1920 crowd preview preserves the hero focal point and blue XP. The tile grid shows no obvious seam, and the gray-background alpha sheet shows no obvious exterior halo at preview scale. Enemy overlap in the lower crowd is a Stage B live readability gate; it is not a blocking cutout fault. Pixel-level alpha quality and phone runtime were not verified. Full output: `/private/tmp/forest_crowd_inspection.txt` (local temporary report).

## Remaining device verification

1. Inspect the game-size assets and assembled A/B/C previews on a phone. Confirm that tree branches and reeds remain legible, mushrooms stay subordinate to pickups, and the hero is easy to spot.
2. Measure live Godot FPS and enemy readability with the forest kit and 150 enemies on a phone after Stage B wiring. The offline 10 s video does not measure runtime performance.
3. Check floor tiling and prop placement while the camera scrolls across the full arena.

## Background detail revision

After the Stage A preview, the developer requested more detail in the background. Codex imagegen produced `art_src/haunted_forest/raw/bio_forest_ground_v3_raw.png` with damp soil, moss, leaf fragments, fine roots, cracks, and small stones. A second request led to a 1024 px ground export and a new low leaf-litter/fern/stone prop along the perimeter. The first 55% detail blend failed the Codex asset inspection because roots and stones repeated visibly. The final export blurs that source by 9 px and blends it at 40%; the A/B/C and 150-enemy previews were regenerated. The final inspector passed the 3×4 tile grid, gray/ground prop cutout check, and 150-enemy still for Stage A. It found faint but nondistracting ground repetition, a readable hero and XP, and no obvious cutout halo. Full results: `/private/tmp/forest_detail_inspection.txt` and `/private/tmp/forest_detail_final_inspection.txt` (local temporary reports). The latest revision has not had a separate art-reviewer pass; developer approval and live phone readability remain pending.

## Ground integration revision

The developer noted that the leaf-litter detail read as a pasted sticker. The compact shape, complete black contour, and bright fern tips made it look like a separate prop against the quiet arena floor. Environment-art references recommend lower contrast for ground detail than for props, irregular transitions between terrain layers, and contact treatment where upright objects meet the ground. Sources: https://neta.art/blog/why-your-tilemap-looks-like-stickers and https://teardownatlas.com/environment-art/grounding.

Codex imagegen edited the leaf-litter source into `bio_forest_ground_scatter_raw.png`: separated, muted leaf and soil marks on transparency, without upright ferns or an enclosing outline. `export_forest.py` exports it at 420 px wide and 55% source alpha. The preview places the marks as floor decals below the scenery layer, varying horizontal orientation. The old leaf-litter prop source and export are retained for provenance but are no longer placed in layouts. A contact-shadow experiment was discarded because its rectangular crop became visible under props. The final Codex asset inspection passed the regenerated A/B/C and 150-enemy stills for Stage A: no visible hard decal border, and hero and XP remain readable. It noted a repeated broad patch shape as optional polish. Full report: `/private/tmp/forest_integration_inspection.txt` (local temporary report). Godot scrolling and phone behavior remain unverified.

## Stage B wiring

The developer approved the Haunted Forest kit in chat on 2026-12-17. `biome_jungle.tres` now uses the Forest ground and variant prop sets. The internal `jungle` ID and resource path are retained so wave rotation and existing references stay compatible; the player-facing name is Haunted Forest. `Arena` tiles the 1024 px ground and `BiomeManager` draws deterministic sprite props and sparse floor scatter without collision. Graybox rendering remains for the later biomes. A Godot desktop runtime capture is `art_src/haunted_forest/previews/bio_forest_runtime_wave_1.png` (540×960, with debug and tutorial overlays). `make import`, `make lint`, `make test`, and both run/main smoke checks passed; the full suite had 375 passing cases.

An offline Gradle debug APK built and installed on the Pixel emulator. The normal first wave showed 60 FPS in the debug overlay; capture: `art_src/haunted_forest/previews/bio_forest_emulator_wave_1.png`. The debug stress button filled 150 enemies and 300 pickups; screenshots showed about 29–30 FPS, and the hero was obscured when bosses and tanks converged. Capture: `art_src/haunted_forest/previews/bio_forest_emulator_stress_150.png`. This stress result fails the density/readability target and needs a later performance and crowd-visibility pass. It is not evidence of real-phone performance. Camera scrolling and A/B/C transitions were not visually checked on the emulator. The Godot exporter reported exit-time scan/editor-setting warnings after a successful APK build; the APK installed and launched.

## Screen-fixed shadow removal

The developer identified dark edge shapes that stayed fixed on the display while the arena scrolled. They came from the ambient fog texture attached to a screen-space `TextureRect` in `Run`. The viewport overlay was removed from `Run` and the Forest biome resource. The alternative is the world-space ground texture, floor-scatter decals and scene props, which move with the camera. The fog source and exported PNG remain archived but are not rendered. Stage A previews were regenerated without the overlay. `make lint`, 375 tests and the run-scene smoke check passed. An offline debug APK was rebuilt and installed on the emulator. Screenshots before and after moving the camera (`bio_forest_emulator_no_fog.png` and `bio_forest_emulator_no_fog_moved.png`) show no fixed dark edge shape, with the floor and props moving in the world. A focused Codex asset-inspector check passed the marked left/right shadow regression (`/private/tmp/forest_no_fog_focused_inspection.txt`). The top rectangular HUD strip and debug panel remain screen-fixed by design. Normal-wave overlay showed 60 FPS in both captures; the earlier 150-enemy stress limit remains open.

## Graveyard reference and player visibility

The developer supplied a moonlit forest graveyard reference. Its useful composition cues are a quiet central route, foliage and broken stone framing the sides, layered silhouettes, and small irregular grass and stone patches. The current kit already contains twisted trees, roots, reeds, lanterns, and broken ruins, so the next pass increases subtle ground-scatter coverage while reducing each decal's size and opacity. It retains the Haunted Forest's charcoal and restrained green palette; the reference's purple moonlit sky, crosses, and candles are not part of this top-down combat floor.

Foreground scenery now fades to 30% opacity only when painted pixels of that specific prop cover the hero's body or upper silhouette. The check uses cached prop images, nine samples around the hero, and redraws only when a prop changes state. Transparent padding around a prop does not trigger fading. The prop returns to full opacity when the hero clears it. The opacity is exposed on `BiomeData` for art tuning. This does not affect enemies, pickups, or ground decals. `make lint`, all 376 tests, and the run-scene smoke test passed; a live phone check of opacity and readability remains open.

An offline debug APK was installed on the Pixel emulator. `bio_forest_emulator_occlusion_before.png` shows the normal wave; `bio_forest_emulator_occlusion_overlap.png` shows only the stump behind the hero faded while nearby scenery stays opaque. The first implementation checked every prop's texture bounds each physics frame and the emulator dropped to about 30 FPS. An A/B build with the overlap call disabled returned to 60 FPS, identifying that check as the cause. A coarse distance rejection now avoids bounds and pixel reads for distant props. The rebuilt APK showed 60 FPS with 11 enemies in `bio_forest_emulator_occlusion_optimized_tree.png`; a later level-up overlay capture showed 56 FPS. These are emulator observations, not phone performance evidence. The 150-enemy stress gate remains open.

## Crowd gate follow-up

The next emulator stress capture (`bio_forest_emulator_stress_after_occlusion.png`) again filled 150 enemies and 300 pickups. The hero was hidden among bosses, tanks and knights, and a steady capture reported 30 FPS. The hero now draws above enemies, with Forest props still above it so their overlap fade continues to work. The revised capture (`bio_forest_emulator_stress_hero_layer_steady.png`) keeps the hero visible at the crowd center, but still reports 30 FPS with 150 enemies, 300 pickups and roughly 190 draw calls. This is a readability improvement, not a performance pass. The roadmap's real-phone 55+ FPS density gate is still unmet and needs profiling on a physical device before further art expansion.
