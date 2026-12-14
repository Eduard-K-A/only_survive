# Plan P1/P5/6.6: Art style, asset pipeline and animation

Status: **Proposed** (2026-12-14). Needs developer approval, and D-064 below, before any asset work.

Covers roadmap 1.1–1.7 (style lock, vertical slice), the P5 asset list (workflow §5.3) and 6.6
(swap graybox for art). Audio is in §8 as a later step.

## 1. Tools checked (2026-12-14)

| Tool | Result |
|---|---|
| Figma | Connected (account handle "Eduard", student team, full seat). Can create files, styles, components. |
| Krita 5.3.5 | Installed. Command-line conversion works with no window: PNG → layered `.kra` → PNG, colours and transparency exact. Krita's own Python runner (`kritarunner`) would not load scripts, so Krita is used for conversion and as the hand-touch-up tool, not for drawing. |
| Python 3 + Pillow 12 + NumPy 2 | Installed. This is where the drawing happens (§4). |
| Blender | Installed. Not needed. |

## 2. Who makes the art (rule change: D-064)

Today D-003, CLAUDE.md and workflow §5.5 say shipped art is made or substantially reworked by the
developer, and AI is for moodboards and placeholders only. The developer now asks that the agent
builds the assets. That needs a new decision before work starts:

**D-064 (Proposed):** Shipped art may be authored by the coding agent as **scripted vector art**:
shapes, outlines and animation written as code in `tools/art/`, rendered to PNG. No image-generation
model is used, nothing is traced, and no other game's assets, names or likenesses are used as input.
Every asset is logged in the ledger with AI use `agent-scripted`. The developer reviews each set
and may repaint any of it in Krita. CLAUDE.md line "AI art only for moodboards/placeholders" and
workflow §5.5 are updated to match. Store questionnaires: say the art was made with an
AI coding assistant writing drawing code, if a store asks.

## 3. Art style: "Chunky Sticker"

Builds on the locked style (D-003, workflow §5.1). What follows makes it **ours**, written as rules
the generator enforces, so every asset matches without relying on taste.

### What we learn from the reference games (lessons, not looks)

| Game | What works | What we do differently |
|---|---|---|
| Survivor.io | Huge crowds stay readable: bright hero, darker ground, loud pickups; heavy glow on skills | Flat 2D stickers, not 3D-rendered chibi; glow only on pickups and hero shots |
| Brotato | Very few shapes per enemy, flat colour, one simple hero mascot; the arena floor stays quiet | Thick even charcoal outline (Brotato's line is thin and loose); our creatures are built from three body shapes |
| Vampire Survivors | Enemy types read at a glance by colour and outline at tiny sizes | Not pixel art (linear filtering, D-012/CLAUDE.md) |
| 20 Minutes Till Dawn | Dark low-detail ground with high-contrast actors and bright projectiles | Our ground is coloured per biome, but kept low in value and saturation |

These come from playing and watching the games; published art breakdowns for them are scarce
(searches found reviews only). General readability sources agree on the same rules: value contrast
first, distinct filled silhouettes, test the busiest moment, not the calm one.

### The rules (the generator enforces them)

1. **Shape language = gameplay role** (matches the 7.4 shape cues already in the game):
   hero = soft round bean (friendly); Chaser = circle blob; Runner = forward-leaning diamond/wedge;
   Tank = rounded square; Elite = its base shape plus a spiked crown. Pickups: XP = gem, coin =
   disc, rarity = square/diamond/star frame.
2. **Outline:** one charcoal `#2B2A2E` outline, 6 px at 256 px source, the same on every asset,
   added by dilating the shape mask (never drawn by hand), so it cannot drift.
3. **Sticker rim (our signature):** a 3 px cream `#F3E6C8` inner rim along the top-left edge
   of every actor and pickup, like a die-cut sticker catching light. Nothing in the reference games
   does this, and it separates actors from any ground.
4. **Shading:** flat fill + one shadow (multiply toward plum, lower-right) + one highlight (top-left).
   Light always from top-left. No gradients except the pickup glow.
5. **Value plan:** ground value 25–40 %, saturation ≤ 35 %; actors 55–90 %; hero is the warmest thing
   on screen; enemies cool/plum; pickups the most saturated. Checked by a test (§6).
6. **Proportions:** big head about 40 % of height, short limbs, big eyes with one shine dot. Enemies
   have one readable face feature each (eye count or mouth) and no fine detail under 8 px at 1×.
7. **Palette:** a fixed list in `tools/art/palette.py` (the workflow §5.1 roles plus 3 biome sets,
   about 32 colours). The generator refuses any other colour.
8. **Silhouette:** every enemy and pickup must be recognisable as a black shape at 64 px and
   different from every other one (checked by a test, §6).

## 4. Pipeline ("art as code")

```
tools/art/*.py (shapes + animation curves)
   → render 4× size, downsample (clean anti-aliasing)
   → outline + rim + shading passes (same code for every asset)
   → assets/<area>/<name>_<state>_<nn>.png at 2× game size (workflow §5.2 names)
   → packed atlas per area (≤ 2048²) + frame list
   → art_src/<name>.kra via Krita (one layer per pass, for hand touch-ups)
```

- One command (`make art`) rebuilds everything, so a palette or outline change updates every asset.
- Krita: if the developer repaints a frame, that `.kra` becomes the source and the generator skips it
  (a `hand_edited` list).
- Figma: UI kit and style page (roadmap 1.2, 6.1): colour and text styles, 9-slice panels, buttons
  (3 states), card, bars, toast, joystick, slots, tabs, dialogs; icons drawn as vectors there and
  exported as PNG. The style rules above go on a "Style" page so the developer can read them.

## 5. Animation plan (the five principles from the transcript)

The transcript's point: a fireball feels alive because of **anticipation, squash and stretch,
follow-through, timing and arcs**, not more particles. Animation research adds one rule for games:
anticipation must not delay the action the player is waiting for, and follow-through must not lock
input. So every item below is **visual only**: no damage, timing, speed or hitbox changes (balance
stays frozen until the playtest).

How it runs: characters are **frame-by-frame sprite sheets in atlases**, drawn through the existing
MultiMesh batches (frame index per instance). Skeletal 2D rigs were ruled out: reported to drop to
20–40 FPS with a few hundred rigs, and we need 150 enemies at 60 FPS. Small motions (lean, squash,
settle, arcs) stay procedural on top of the frames, as 7.3 already does.

| Principle | Where in our game | How |
|---|---|---|
| **1. Anticipation** | Hero shot | 3-frame lean-back + muzzle glow gathering, started 0.08 s *before* the cooldown ends, so the shot still fires on time |
| | Runner dash, Elite attack | Crouch + flash 0.15–0.25 s before moving (Elite telegraph is in the asset list) |
| | Level-up | Screen dims and the hero glows 0.1 s before the cards slide in |
| **2. Squash & stretch** | Projectile | Stretched along its direction by speed (1.0–1.6×), volume kept (width shrinks) |
| | Enemy hit | Already squashes (7.3); keep, tune with real art |
| | Pickups | XP/coins squash on landing, stretch when the magnet pulls them |
| | Hero | Run cycle: squash on foot-down, stretch on push-off; start/stop squash (7.3) |
| **3. Follow-through & overlap** | Hero after shot | Body settles back over 2 frames; ears/hood lag one frame behind the body |
| | Projectile trail | 3–4 fading ghosts that lag behind, drawn in the same batch |
| | Impact | Burst keeps flying in the projectile's direction; death debris keeps the enemy's momentum |
| **4. Timing** | Hit-stop | Keep the 0.06 s whole-game freeze for elite kills (7.3). Add a **per-enemy** 2-frame freeze on every hit (only that enemy holds its pose), so normal hits feel solid without freezing the crowd |
| | Frame rates | Run 12 fps, idle 6–8, death 6–10 frames (workflow §5.2); hit flash 1 frame white |
| | Ease | Fast-in for attacks, slow-out for settles; no linear motion except projectiles |
| **5. Arcs** | Damage numbers | Pop up and fall away on a parabola with small random sideways drift (today they rise straight) |
| | Sparks, debris, coin/XP drops | Fly on parabolas and bounce once before resting |
| | Exception | Projectiles keep a **straight** path: the player must read where shots go; only their trail wobbles |

Reduce motion (7.4) turns off: per-enemy freeze, trails, debris arcs (fade instead), screen shake,
anticipation glow. All new numbers go in `FeelConfig` .tres and need approval like 7.3's did.

### Animation list (vertical slice first)

| Asset | States (frames) |
|---|---|
| Hero | idle 6, run 8, shoot 5 (3 anticipation + 2 settle), hit 3, death 8, hub idle 8 |
| Chaser / Runner / Tank | move 6, hit 2, death 6; Runner + dash windup 3 |
| Elite | base enemy + crown, telegraph 4, aura loop 6 |
| Projectile | loop 4, muzzle 3, impact 5 |
| Pickups | idle pulse 6, land squash 3, magnet stretch 2 |
| VFX | hit spark 4, death poof 6, level-up 8, rare sparkle 6, biome wipe 8 |

## 6. Checks (tests, so the style cannot drift)

- **Silhouette test:** every enemy and pickup rendered black at 64 px; overlap between any two types
  < 70 % (IoU). Fails the build otherwise.
- **Value test:** median luminance of every actor ≥ 20 points above its biome ground.
- **Palette test:** every opaque pixel's colour family is in the palette.
- **Name and size lint** (roadmap 1.6): names, 2× sizes, atlases ≤ 2048, no `_ph` in release.
- **Density scene** (roadmap 1.7): 150 animated enemies on each biome; FPS on the emulator now,
  phone later.
- Screenshot review of each set before it goes in.

## 7. Order and commits

1. Decision D-064 + docs (CLAUDE.md, workflow §5.5, ledger columns). 
2. Pipeline core: palette, outline/rim/shading passes, atlas packer, `make art`, checks of §6. (1.6)
3. Style sheet: hero + 3 enemies + pickups, still frames, side by side on the Jungle ground, for
   approval of the look **before** animating. (1.1, 1.3, 1.4) ← developer review stop
4. Figma: style page, colour/text styles, base UI kit. (1.2)
5. Vertical slice animation (§5 list) + density scene + frame index in the batches. (1.5, 1.7)
6. Animation principles in code: anticipation, trails, per-enemy freeze, arc numbers/drops. (FeelConfig values for approval)
7. Swap graybox for art in the run (6.6), emulator check at 150 enemies.
8. P5 remainder: Tank, Elite, biome tints and props, icons, VFX, then store art from gameplay.

## 8. Audio (later, separate approval)

SFX can be made the same way (synthesised in code, workflow §8 list, OGG mono). Music is harder to
script well; options to decide later: simple generated loops, a licensed pack (CC0, logged), or
commissioned.

## 9. Risks

- Scripted art can look stiff. Mitigation: the step-3 review stop, and Krita hand touch-ups.
- "Our own style" is judged by people: the step-3 sheet is where the developer accepts or changes
  the rules in §3.
- Frame atlases raise memory; budget one 2048² atlas per area, checked by the lint.
