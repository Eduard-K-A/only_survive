# Plan P1/P5/6.6: Art, animation and asset production

Status: **Approved by developer, final (D-071)** (2026-12-15). Rules: D-064 (AI agents make the art, Claude
orchestrates), D-065 (art first, code later), D-066 (style = `docs/art_bible.md`), D-067 (healing
pickup in the game), D-068 (style test v2 approved, designs locked, production tool chosen).

## 0. Rule: art first, code later (D-065)
- **Stage A, art only.** Briefs, generation, cleanup, review, previews. Touches only `art_src/`,
  `assets/`, `tools/art/`, `docs/`, Figma. No change to `scripts/`, `scenes/`, `resources/`,
  `tests/` or `project.godot`.
- **Stage B, into the game.** Per set, only after the developer writes "approved: <set>" in chat.
- Every set passes `art-reviewer` (§7) before the developer sees it.

## 1. Can Claude draw this style?
**No, not at the reference quality.** Claude can draw with code (clean shapes, flat or cel
colour), which suits simple vector styles. This bible asks for hand-inked irregular lines,
hatching, chipped armour and torn cloth: that is what image-generation models do well and code
does badly. So (D-064) image agents draw, and Claude runs the pipeline around them:

| Claude does (orchestrator) | Image agent does |
|---|---|
| Writes every brief from the bible (role, silhouette, accent, size, camera, states) | Draws concepts, characters, props, backgrounds, icons |
| Keeps the reference set and style anchor images, feeds them to every request | Keeps the style when given references |
| Post-processes: background removal, palette lock to the bible HEX values, outline and size normalisation, padding trim, pivots, naming | — |
| Builds animation (§5) and sprite sheets/atlases | Draws the separate body parts and key poses |
| Runs the automatic checks (§6) and `art-reviewer`, fixes or re-briefs | Redraws on feedback |
| Logs every asset (tool, model, date, prompt id) in `asset_ledger.md` | — |

## 2. Tools checked
- Figma: connected (also has an image-generation tool).
- Canva: connected (has an image-generation tool).
- Krita 5.3.5: headless conversion works (PNG ↔ layered `.kra`); used for cleanup and touch-ups.
- Python + Pillow + NumPy + SciPy: post-processing, rigging, sheets, checks.

## 3. Image tools (D-068, D-071)
- **Characters, enemies, animation parts, pose variants: Codex built-in `image_gen`** (ChatGPT
  plan), run by Claude with `codex exec`, approved references attached with `-i`. Verified
  2026-12-15: keeps a character's design from its reference. Command and settings:
  `docs/agent_usage.md` §4. Uses ChatGPT plan limits.
- **Everything else too (D-081): props, tiles, icons, backgrounds, bosses, one-off concepts and
  every animation pose/frame are made with Codex `image_gen`.** Figma `generate_image` is no
  longer used for art; the rig only fits and assembles Codex frames.
- **Storage:** Codex saves straight to its final path in `art_src/` (git + LFS is the archive).
  Figma gets only review sheets (lineups, comparisons, animation frame strips) and UI-bound
  images (icons, buttons, portraits); raw images, parts and frames stay in the repo.
- **Krita:** fixes for AI faults, part separation and hidden-area fill, value grading across a
  set; layered `.kra` sources in `art_src/` (LFS). Prefer a Codex redraw; Krita for small fixes.
- Every output lands in `art_src/`, is cut out, checked (§6), reviewed (§7) and logged in the
  ledger with tool and model.
- Fallbacks, only with the developer's OK: Scenario, Gemini / GPT Image API. Canva: not used.

### Prompt rule: descriptive, detailed, accurate (D-070)
Every image request is written in full; never a short or vague prompt. Each one states:
1. **Purpose and use:** asset type, where it appears, in-game size (e.g. "Chaser enemy sprite, ~110 px tall on a 1080x1920 portrait screen").
2. **References:** which attached image is which, and what must match exactly ("Image 1 is the locked Chaser: keep its head shape, teeth, eyes, spikes, loincloth").
3. **Subject in detail:** body shape and proportions (chibi, head ~40 %), every feature, clothing, weapon and which hand holds it, counts ("ONE spear", "three knuckle spikes").
4. **Pose and view:** action, facing direction, three-quarter top-down view, full body, centred.
5. **Style:** the prompt block below, unchanged.
6. **Colour:** exact bible HEX names for value and accent ("Slate Gray #55565B body, Crimson #872D35 eyes only").
7. **Constraints:** plain pure white #FFFFFF background, one subject, no text, letters, letter-like runes, logos, outer glow, scenery or cropping.
8. **Output:** exact file path and name under art_src/.
Facts in a prompt come from the art bible, the plan or approved references only; never guessed.
Repeat the unchanged details on every fix round so nothing drifts.

### Prompt block (prefix of every request)
Original 2D asset for a top-down mobile dark-fantasy survivor roguelite. Chibi proportions (head
about 40 % of height, short limbs). Bold thick hand-inked near-black outer outline, thinner interior
lines, slightly rough ink. Three-value grayscale cel shading, crosshatching only in deep shadows,
chipped armour, torn cloth. Mostly monochrome; saturated colour only for the asset's accent
(bible §3). Three-quarter top-down view, centred, full body, plain flat light background, no text,
no letters or letter-like runes, no labels, no logos, one subject only.

## 4. Content in scope (from the bible + D-067)
| Area | MVP (Stage A first) | Later |
|---|---|---|
| Hero | The locked hooded lantern wanderer (bible §4b): idle, move, attack, hit, death, hub idle | Other classes (Knight, Ranger, Mage, Assassin, Druid) |
| Enemies | Chaser, Runner, Tank, Elite (already in the game) + **Speedster, Boss** (new gameplay, Stage B needs GDD + balance values) | Biome variants of each |
| Biomes | **4 in the MVP (D-083):** the game's 3 restyled, Jungle → **Haunted Forest** (done), Pyramid → **Desert Wasteland**, Graveyard → **Ruined Kingdom (royal graveyard)**, plus a new 4th, **Frozen Tundra**; each with ground, 6–8 props, edge framing, ambient overlay, A/B/C layouts | Volcanic Depths, Shadow Realm |
| Pickups | XP crystal S/M/L, coin, diamond, item drop by rarity, **healing pickup**, chest | Upgrade tokens |
| Weapon / VFX | Hero projectile + muzzle + impact; hit spark, death breakup, level-up, rare sparkle, biome wipe, elite telegraph, boss telegraph | Skill families (fire, ice, lightning, poison, arcane, physical) |
| Icons | 8 run upgrades, 5 permanent, ~12 equipment in 4 slots, 15 UI icons, rarity frames | — |
| UI kit | Panels, buttons ×3 states, cards, bars, toast, joystick, slots, tabs, dialogs (Figma, bible §7) | — |
| Store | Icon, adaptive layers, feature graphic, screenshots | — |

Names follow the project scheme (`enm_speedster_move_03.png`, `bio_forest_prop_root_02.png`), not
the bible's examples.

## 5. Animation
Image models cannot keep a character identical across 8 frames, so animation is built, not
generated frame by frame:

1. **Layered parts.** The agent draws each character as separate parts on the bible's layer list
   (body, head/face, armour, accessories, weapon, effects) in one consistent pose, plus a few key
   poses where a part must change shape (open mouth, attack swing).
2. **Offline cutout rig.** Claude rigs the parts in `tools/art/` and renders every frame to a flat
   sprite sheet. The game plays plain frames (no runtime skeletons: those were measured too slow
   for 150 enemies). Hand-drawn smear and impact frames from the agent are mixed in where a rig
   looks stiff.
3. **The five principles** (from the brief) are built into the rig curves:

| Principle | Where |
|---|---|
| Anticipation | Hero lean-back before each shot (started early, so firing time is unchanged); Speedster/Runner crouch, Elite and Boss telegraphs |
| Squash & stretch | Projectile stretched by speed; enemy squash on hit; pickup squash on landing; hero run cycle |
| Follow-through & overlap | Capes, scarves, chains and horns lag the body; hero settles after a shot; bursts and debris keep momentum |
| Timing | Holds and easing in the frames; in-game freeze (per-enemy 2 frames, whole game on elite kills) is Stage B |
| Arcs | Sparks, debris, coin/XP/heal drops and damage numbers on parabolas; projectiles stay straight for readability |

### Animation sheet per asset (final)
| Asset | States and frames | Principle notes |
|---|---|---|
| Hero | idle 6 @ 8 fps (breathing, lantern sway); run 8 @ 12; attack 5 (2 lean-back + lantern flare, 1 release, 2 settle) @ 15; hit 3 @ 12; death 8 @ 10; hub idle 8 @ 6 | Cloak hem and lantern lag one frame (overlap); squash on foot-down |
| Speedster | run 6 @ 14; hit 2; death 6 | Low crouch-spring cycle on an arc; ears/horns lag |
| Chaser | move 6 @ 10; hit 2; death 6 | Heavy lean, claws swing on arcs |
| Runner | run 8 @ 12; hit 2; death 6 (bones scatter on arcs) | Scarf trails 2 frames behind |
| Tank | walk 6 @ 8; hit 3 (squash); death 8 | Slow, weighty footfalls with a dust puff; cracks pulse brighter on hit |
| Elite | walk 6 @ 10; telegraph 4 (spear raise, purple flare); attack 4; hit 2; death 8 | Long anticipation = readable danger |
| Boss | idle 6; walk 6; 2 telegraphs 6 each; slam 6; phase change 8; death 10 | Designed after the slice |
| Pickups | idle pulse 6 @ 8; land squash 3; magnet stretch 2 | Drop on a parabola, one bounce |
| Projectile | loop 4 @ 15; muzzle 3; impact 5 | Stretch by speed, 3-4 ghost trail, impact burst continues forward |
| VFX | hit spark 4; death breakup 6; level-up 8; rare sparkle 6; heal 6; biome wipe 8 | Charge → release → impact → fade |

Frame budgets (bible + workflow §5.2): run 8 @ 12 fps, idle 6 @ 6–8 fps, attack 5–6, hit 2–3,
death 6–8, special 6–10 (elite/boss only); common enemies at the low end.

Reduce motion (7.4) will turn off trails, debris arcs, freezes and shake in Stage B.

## 6. Automatic checks (`tools/art/`)
- Palette: opaque pixels quantised to the bible palette; report colours outside it.
- Silhouette: every enemy and pickup as a black shape at 64 px; overlap between any two types < 70 %.
- Value: actors stand out from their biome's arena ground (median luminance gap).
- Accent budget: bright accent pixels within the bible's 3–8 % focal range per actor.
- Technical: names, source sizes, frame canvas equal across a sheet, pivots, no halo on edges,
  atlas ≤ 2048².
- Crowd preview: still + 10 s video of 150 animated enemies on each biome with HUD mock.

## 7. Review loop
Brief → generate → **asset inspector** → post-process / assemble → **asset inspector** again → checks → **`art-reviewer`** (PASS / FIX / FAIL, max 3 fix
rounds) → developer ("approved: <set>").
Rule (D-072): after every image generation and after every assembly (cutouts, rig pose, sheet,
UI composition) the asset inspector (UI/UX + 2D design; on Codex via `tools/art/inspect.sh`, D-080) checks the result: right
character, part placement, design details, readability, cutout quality, AI faults. Its FIX items
are fixed before the next step.
Rule (D-074), stickman first: every humanoid character starts as a plain stickman built by Claude in
`tools/art/rigs/<name>.json` (joints, bone lengths, pivot of each part, draw order, base pose
measured from the approved reference) and rendered as `<name>_stickman.png`, with an overlay on
the reference. The asset inspector checks proportions and joint placement against the
reference before any part is generated. Parts are then generated and fitted to the stickman:
each part is scaled to its bone length, its pivot pinned to its joint, rotated to the bone
angle, coloured per the bible; the same stickman drives every animation pose.
Rule (D-073), misaligned body parts: a part is first moved/rotated only within its natural
joint range. If it still does not sit correctly (wrong angle, hand or foot off its place,
seam or gap), it is not forced: Codex redraws that ONE part at the correct angle and
placement, with the reference and the current assembly attached and the exact joint position
and angle described; then reassemble and inspect again. Reports in `docs/art_reviews/<set>-<date>.md`.

## 8. Order
**Stage A**
1. ~~Style test~~ **Done, approved v2** (D-068; `docs/art_tests/`, Figma page "Art style test").
2. ~~Style anchor set~~ **Done, review PASS** (`art_src/reference/`, sheet
   `docs/art_tests/reference_set_v2.png`, Figma page "Reference set"); **approved by developer 2026-12-15**.
3. ~~Hero~~ **Done, review PASS, approved by developer 2026-12-15** (`approved: hero`). Animated
   from the approved `ref_hero.png` cut into layers (`tools/art/animate_ref.py`, rig
   `tools/art/rigs/hero.json`): idle, run, attack, hit, death, hub idle in `art_src/hero/anim/`.
   Review log `docs/art_reviews/hero-anim-2026-12-15.md`. Attack flare is runtime VFX.
4. Common enemies (Speedster, Chaser, Runner, Tank), then Elite and Boss with telegraphs. Elite knight = D-078, Boss = D-079: art first; both have approved values in `balance_data.md` before code (roadmap 1.8, 1.9). Speedster approved 2026-12-15 (A-014; not wired, needs GDD + balance). Chaser approved 2026-12-15 (A-015), in game (A-016). Runner approved 2026-12-15 (A-017), in game (A-018). Chaser and Runner were both checked on the emulator by the developer. Tank in progress.
5. Haunted Forest biome kit + crowd preview (first complete vertical slice, bible §14 gate).
6. Pickups incl. healing, projectile and combat VFX.
7. Icons, UI kit in Figma. Icons approved 2026-12-19 (A-032), kit approved 2026-12-19 (A-033), wired into the game (A-034).
8. The other three biome kits (D-083), one at a time, each the same way as the Forest (concepts,
   A/B/C layouts, ground, 6–8 props, scatter, crowd preview, inspector, reviewer, developer
   approval, phone readability check), plus the four arena-border pieces (§8a):
   1. Desert Wasteland (Pyramid restyled): layouts and kit approved 2026-12-19 (A-035)
   2. Ruined Kingdom (Graveyard restyled): layouts and kit approved 2026-12-19 (A-037), wired into waves 7-9
   3. Frozen Tundra (new 4th biome; needs a biome resource and schedule change in Stage B): layouts and kit approved 2026-12-20 (A-042), wired into waves 10-12
9. Store art from approved assets.

**Stage B** (per approved set): sprite frames in the batches, healing pickup and new enemies in
code with GDD + `balance_data.md` values for approval, in-game animation timing (FeelConfig),
graybox swap (6.6), theme from Figma (6.1/6.2), density check at 150 enemies.

## 8a. Arena border (developer request 2026-12-19)
Every biome frames the edge of the 3000 x 3000 arena with its own border, so reaching the edge
looks like a canyon wall, temple ruin or tree line instead of a hard stop.

- **Where:** a band of `border_px` (balance_data.md) just outside the playable rect. The hero and
  the prop scatter stay inside the rect. The camera may scroll onto the band, so at the edge the
  screen shows the border like the layout concepts. Enemies still spawn off screen and walk in
  across it.
- **Art per biome (Codex, same review loop):** four pieces, drawn from the approved layouts and
  props:
  - a tileable top strip (cliff or wall seen from above)
  - a tileable side strip (the left side, mirrored for the right)
  - a tileable bottom strip (low foreground rocks)
  - a corner (mirrored for the other three)
  Each strip is opaque on its outer side and has a ragged, transparent inner edge onto the
  ground. Past the band, the screen fades to Ink Black.
- **Code:**
  - `BiomeData` gets the four border textures.
  - `Arena` draws the band, tiling and mirroring, and cross-fades it on a biome change like the
    ground.
  - The camera limits grow by `border_px`.
  - A biome without border art keeps the old edge line.
- **Order:** Haunted Forest and Desert Wasteland now. Ruined Kingdom and Frozen Tundra add the
  four pieces to their Stage A kit lists (step 8).

## 9. Audio (separate approval later)
SFX can be synthesised or generated; music options (generated, CC0 pack logged, commissioned)
to decide later.

## 10. Risks
- Style drift across many generated assets → trained style model, fixed reference set, palette
  lock, reviewer.
- Generated art is rarely sprite-ready (soft edges, stray marks, wrong angle) → cleanup pass and
  re-briefs; budget about 2–4 generations per accepted asset.
- Store rules: some stores ask about AI-generated content; the ledger records tool and model per
  asset so the answer is accurate.
- Licence: use only tools whose terms give us commercial rights to the output; check before
  production (part of the tool decision).
- Scope: Speedster, Boss, healing and 3 extra biomes add gameplay work in Stage B and P8 time.
