# P1 UI kit v2 — Figma design plan

## 1. What is weak now

- Plain black buttons and flat bars clash with ornate metal frames; the white component sheet conceals their behavior over combat art.
- The screen sheet covers only HUD, level-up and pause. Level-up leaves much of the screen empty while rank fractions and descriptions are tiny. The card sheet repeats Vitality at every rarity, hiding real content hierarchy.
- In-game camp is stacked text and identical rows, without a setting for the hero. Pause numbers align unevenly. Level-up's plain heading clashes with framed cards, whose copy shrinks over busy forest art. HUD labels lose contrast beneath the scrim.

## 2. Identity

Make the interface the wanderer's field kit: near-black ink, chipped iron, worn stone, bone-white lettering and parchment labels. Use heavy irregular outer contours, thin inner cuts, three-value shading and restrained hatching. Broad rectangles carry controls; rounded wells suggest healing; sharp notches mark danger. Keep ornament at corners.

The lantern's soft orange highlights Play, Resume and the camp hero; it is never generic trim. Forest emerald, desert gold and kingdom earth brown tint *ambient backing only*. HP red, XP cyan, boss crimson, rarity colors and currency gold keep fixed meanings. Rare blue stays on UI borders. Use inscription-style display headings and clear sans serif for values and actions. Motion has a brief press sink, restrained selection light and measured panel reveal. Reduced motion preserves every state.

## 3. Components and screens

Build reusable variants for: primary and secondary buttons (default, pressed, disabled; focus/hover for desktop preview); icon button; small, medium and modal iron/stone panels; upgrade cards (common, rare, epic, legendary, each selected and unavailable); equipment and shop cards (owned/equipped, buyable/too expensive/maxed); HP, XP and boss bars (full, partial, critical/empty); coin and diamond chips; tabs (selected/unselected); toggles and sliders (on/off, focused, disabled); confirmation and information dialogs; normal and rare toasts; floating joystick (idle/drag, left/center/right preview); empty/filled/selected equipment slots; tooltips; rarity, level, new, equipped and cost badges. Rarity must use label and frame shape as well as color.

Mock at 1080 × 1920: hub/camp with hero, Play, equipment, upgrades, records and settings navigation; combat HUD over each approved biome; level-up with three distinct upgrades; pause with run stats and actions; results win and lose; permanent shop; inventory/equipment list and item detail; settings with audio, control side/size, text scale and reduced motion; tutorial move/collect/pick with Skip. Include wave banner and toast on the HUD. Show long names and low HP in at least one screen.

## 4. Asset pipeline

Codex `image_gen` draws the hand-inked raster pieces under D-081: iron/stone frame families, button faces, card corners/rims, slot frames, restrained parchment texture and any new pictograms. Reuse approved A-032 icons where they fit. Each request follows D-070's eight parts: purpose/phone size, named approved references, exact subject, view, fixed style block, bible HEX colors, constraints, output path. For these UI cutouts, specify a flat magenta background for script removal, one isolated piece, no text or baked glow. Save source in `art_src/ui/`; script-clean the magenta, inspect alpha edges, trim padding, normalize weight and palette, then make Figma-ready exports. Text, layout, fills, scrims, bar progress, selection tint, badges and touch regions stay editable vector layers in Figma.

At 1080 × 1920, draw 9-slice sources at 2× display size. Mark slice boundaries; never stretch screws, chips or hatching. Keep a quiet center and separate glows. Document display size, margins and content inset. After approval, map frames to Godot `StyleBoxTexture` and Theme overrides; bars use framed fills and native text.

## 5. Figma build order and gates

Use the existing file `HQE9LqTSW5MWAe69Km0LXK` only. Add pages **V2 / Direction**, **V2 / Components**, **V2 / Screens**, **V2 / Handoff**. First place a palette/material board beside approved hero and biome crops; developer checks identity and color semantics. Next build named components and variants with 9-slice notes; developer checks states, rarity and phone-scale legibility. Then compose camp, combat and level-up; developer checks hierarchy over real art. Finish pause, results, shop, inventory, settings and tutorial; developer checks flows and edge cases. Handoff records approved frames, dimensions, tokens and export names.

## 6. Review loop

Brief → Codex art → `tools/art/inspect.sh` after each generation → cleanup/assembly → inspector again → phone-size Figma review → `art-reviewer` PASS/FIX/FAIL (up to three fix rounds) → developer approval of the V2 set → code. Record each asset in the ledger. Check contrast on all three approved biome backgrounds, 96 px minimum touch targets, safe-area insets, readable value labels, 36–40 px minimum body/action text at 1080-wide reference size, and text-scale steps at 100/115/130%. View screens on a phone before approval.

## 7. Risks and open questions

1. Should the camp show one quiet biome backdrop or a dedicated campsite illustration? The latter needs a new approved art asset.
2. Which results actions and reward breakdown are essential on win and lose screens? Confirm against the intended game flow before final layouts.
3. Confirm the target device safe-area extremes and whether the 96 px target also applies to HUD icon controls.
4. Intricate raster corners can crowd narrow cards; approve the simplest readable frame at actual phone size.
