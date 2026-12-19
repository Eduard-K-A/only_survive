# Art Bible — ONLY SURVIVE (D-066)

Status: **Locked** with the approved style test v2 (D-068, 2026-12-15) and reference set v2.
Canonical references (fed to every generation): `art_src/reference/ref_<name>.png`. Look references:
`docs/art_tests/style_test_screen_v2.png`, `docs/art_tests/style_test_lineup_v2.png` (row A).

Source: the developer's "Roguelite Survivor Game Art Bible" (2026-12-15), condensed. Reference
boards in `docs/art_refs/` are inspiration; the written rules and HEX values here are authoritative.
Project naming (workflow §5.2) still applies.

**North star:** a hand-inked, chibi dark-fantasy world where grayscale forms establish a unified
identity and selective color makes every important gameplay signal instantly readable.

## 1. Principles
1. Readability before detail (player, enemies, shots, pickups, hazards distinguishable in a crowd).
2. Consistency before variety (same linework, shading, proportions on every asset).
3. Silhouette before surface detail.
4. Selective color: grayscale is the base; saturated color only for gameplay information.
5. Modularity: layered parts and families (body, face, armor, accessories, weapon, effects).
6. Mobile performance: small textures, little transparent padding, controlled overdraw and frames.
7. **Camera rule:** judge every asset at in-game size. A detailed concept that becomes a gray blob
   at 80–120 px fails.

Combat hierarchy, highest first: player, player HP, immediate danger, boss telegraphs, level-up
choice → elites, projectiles, hazards, XP, healing → common enemies, attack effects → scenery,
props, ambient particles. Not everything may glow.

## 2. Style
| Attribute | Target | Avoid |
|---|---|---|
| Proportions | Compact chibi bodies, big heads, exaggerated hands, horns, armor, weapons | Realism; mixed proportions |
| Linework | Dark heavy outer contour, thinner interior lines, slight hand-drawn irregularity | Hairlines, sterile vector edges |
| Shading | Three-value cel shading, selective crosshatching | Airbrushed gradients, realism |
| Texture | Chipped armor, rough/torn cloth, cracks, skull motifs, ink hatching | Noise that hides the silhouette |
| Lighting | Controlled rim light, local magical glow | Bloom that erases edges |
| Detail | Low on common enemies; medium on player and elites; high on bosses and key art | Equal detail everywhere |

Line weights (relative): outer silhouette 100 %; major internal contours 55–70 %; small details
(eyes, seams, runes) 25–45 %; hatching 20–35 %. Use near-black charcoal ink; pure black only for the
deepest shadows, eye sockets and emphasis.

Shading: base value → one hard-edged shadow shape → one small highlight on the upper plane.
Materials: metal sharp highlights; cloth broad folds; bone matte planes and cracks; magic bright
simple shapes. Hatching only in cloth folds, under plates, rough stone, deep creases.

Shape language: spikes/triangles = aggression, speed, danger; round = soft, low threat, healing;
broad rectangles = weight, tanks, shields; tall verticals = authority, magic, elites, bosses;
asymmetry = corruption, supernatural threat.

## 3. Color
Allocation guide: 75–85 % grayscale or muted, 10–20 % biome/faction accent, 3–8 % bright focal color.

Grayscale: Ink Black `#171719` · Dark Charcoal `#303034` · Slate Gray `#55565B` · Stone Gray `#85868A`
· Ash Gray `#B6B5B1` · Bone White `#E5E1D7` · Ivory `#F5F0E5` · Paper `#FAF7EF`.

Accents: Arcane Purple `#8B50D8` · Dark Violet `#512B83` · Blood Red `#D94343` · Crimson `#872D35`
· Toxic Green `#8CCB55` · Emerald `#367D50` · Lightning Blue `#53BCEB` · Ice Cyan `#8AE5E8`
· Flame Orange `#F28B35` · Golden Yellow `#F4C84A` · Earth Brown `#79543C` · Nature Green `#718D45`.

Meanings (never reuse a color for an unrelated meaning). **Warm orange light = the player** (hero lantern,
eyes, rim, fire bolts); the Boss core uses harsher red-orange (`#872D35` → `#D94343` with a jagged shape),
never the hero's soft round glow. purple = arcane, shadow, elite, curse, epic;
red/crimson = damage, danger, rage, corruption, enemy eyes; green = nature, poison, regeneration;
blue/cyan = ice, lightning, energy, XP; orange = fire, explosion, boss core; yellow/gold = reward,
lightning, legendary, coins.

## 4. Characters
Designed for the top-down / three-quarter camera: show head, shoulders, weapon and feet; facing
direction clear; capes and effects never hide the collision shape.

| Archetype | Role | Body | Identifiers | Accent |
|---|---|---|---|---|
| Speedster | Fast, low HP | Small, low, animal-like, strong legs | Swept-back horns, sharp mask, streaks | Red |
| Chaser | Melee pursuer | Medium, hunched, forward-leaning | Long claws, teeth, shoulder spikes | Crimson |
| Runner | Fast flanker | Lean, long legs, taller, humanoid | Trailing scarf/cloth, long stride | Yellow |
| Tank | High-HP blocker | Large, broad, low center | Heavy plates, shield armor, thick limbs | Green |
| Elite | Miniboss | Medium-large, upright | Ornate armor, unique weapon, glowing eyes | Purple |
| Boss | Wave climax | Very large, asymmetric, layered | Horns, chains, oversized armor, glowing core | Orange |

Animation states: idle, move/run, attack (telegraph before the hit), hit (short), death (quick
breakup that keeps pickups readable), special (elite/boss only).

Player: the clearest focal point; distinct silhouette; one stable accent not used by common enemies;
ground shadow; hitbox simpler than the sprite. Hero classes share one body standard and differ by
headgear, weapon, cape and accent (Knight, Ranger, Mage, Assassin, Druid as later options).

Source canvas: common enemy 128–192 px; player/standard 256 px; elite 256 px; boss 512 px;
projectile 64–256 px; props 64/128/256 px; UI icon 128 px.

## 4b. Locked designs (style test v2)
Value rule: the hero is the lightest figure (Ivory/Bone White + warm orange); every enemy is clearly
darker (Slate/Charcoal) with near-black outlines; Tanks may sit one step lighter than the crowd.
All share chibi proportions (head about 40 % of height, short limbs).

| Who | Locked design | Accent |
|---|---|---|
| Hero | Small hooded wanderer, ivory/bone cloak, warm rim light, **lantern held out in one hand, no staff**, orange glowing eyes; fires warm orange fire bolts. No blue anywhere | Flame Orange `#F28B35` |
| Speedster | Four-legged horned beast, low to the ground, bone skull mask, thin legs; body graded one step darker (Slate) in production | Red eyes |
| Chaser | Hunched big-headed ghoul, teeth, oversized claws, shoulder spikes | Crimson eyes |
| Runner | Chibi skeleton mid-stride, big skull, long torn muted-yellow scarf | Yellow eyes + scarf |
| Tank | Broad stone-and-iron golem, ONE tower shield on its near/left arm, spiked iron gauntlet on the right, two stone ridges on the shoulders, glowing green cracks | Toxic Green cracks + eyes |
| Elite | Horned knight, spiked armor, torn cape, ONE spear (small torn pennant allowed); **1.4× Chaser height**; purple only in eyes, chest gem and inner rim; **in-game purple ground glow required**; no outer glow baked in; never letter shapes | Arcane Purple |
| Boss | Big-headed (≈30 % of height) corrupted warlord-beast, open fanged face, uneven broken horns, ram-skull pauldron on one shoulder, skeletal claw dragging a chain (keep the chain end thick), short torn cloak, jagged cracked chest core | Crimson → Blood Red |

Fixes carried from the v2 review into production: same Speedster everywhere, no blank or fused
figures, no letter-like marks, dim edge lanterns, short burn tints that do not read as hero orange.

## 5. Weapons, pickups, VFX
Projectiles must never look like enemy shots or decoration: arcs = sharp crescent; bolts = narrow
pointed shape; orbs = clear core + restrained glow; explosions = jagged ring that fades fast; beams
need a charge-up.

Skill families: fire (orange, flame), ice (cyan, crystal), lightning (yellow/blue, bolt), poison
(green, vial/cloud), arcane (purple, rune/circle), physical (gray/red, blade/impact).

Pickups: XP = bright faceted crystal (Lightning Blue, the only blue in combat besides the XP bar); coin = warm gold disc with bold mark and glint;
**healing = round, distinct red-and-ivory heart/cross symbol that cannot be mistaken for a shot**;
chest = compact, clear lid and lock, glow only for high value; upgrade token = framed emblem with
rarity border.
Approved pickup set (2026-12-19, A-027): diamond = Ivory gem with a Golden Yellow rim and facet
lines and a sharp lower point (never bone-white alone, never round); world item drops show rarity
by shape and frame only (common square, rare rhombus with a gold bead, epic star with an Arcane
Purple core), and **blue for rare stays in UI borders only** because blue is XP in combat. The
chest's saturated Earth Brown wood is an allowed exception for this one jackpot pickup; biome
kits do not copy it. Pickups draw above enemies in game.

VFX: readable center; short particles for common attacks; charge-up → release → impact → fade timed
to the real hit; shape still readable without color; fewer particles in big crowds.

## 6. Biomes
All biomes share line quality, grayscale base, cel shading and stylization. Each is a kit: ground,
props, perimeter dressing, ambient overlay, lighting tint. The **center arena stays low-detail and
low-contrast**; rich scenery goes to the edges; no prop may resemble a pickup, enemy, eye, shot or
hazard.

| Biome | Accent | Props | Variants A / B / C |
|---|---|---|---|
| Ruined Kingdom | Earth brown + muted orange | Walls, towers, cracked paving, statues, dead trees | Castle courtyard / Collapsed village / Royal graveyard |
| Haunted Forest | Emerald + toxic green + teal | Twisted trees, roots, mushrooms, spirit lanterns | Dense forest / Forest ruins / Poison swamp |
| Desert Wasteland | Golden yellow + earth brown | Dunes, buried temples, bones, obelisks | Open dunes / Buried temple / Bone canyon |
| Frozen Tundra | Ice cyan + blue-gray | Ice cliffs, frozen ruins, crystals | Snowfield / Ice cavern / Frozen fortress |
| Volcanic Depths | Crimson + flame orange | Lava cracks, basalt, chains, vents | Lava plain / Basalt cavern / Burning fortress |
| Shadow Realm | Dark violet + arcane purple | Floating rocks, portals, void crystals | Floating islands / Void temple / Fractured dimension |

Layers: sky → far background → midground → arena ground (quiet) → sparse gameplay props →
foreground edge framing → low-opacity atmosphere (fog, ash, snow, motes).

## 7. UI
Dark panels `#171719` / `#303034`, borders `#85868A`, text `#F5F0E5` / `#B6B5B1`. HP `#D94343`, XP
`#53BCEB`. Rarity: common `#B6B5B1`, rare `#53BCEB`, epic `#8B50D8`, legendary `#F4C84A`. Icons: one
shared square/shield frame, one central symbol, thick contours, checked at final phone size.

## 8. Quality checklist (every asset)
Grayscale base and accent rules · heavy outer line, thinner inner lines · silhouette readable at
game size · distinct from ground and neighbours · color meaning consistent · fits the top-down
camera · clean transparent edges · frames aligned, same canvas · no needless detail or overdraw ·
belongs beside the approved slice assets · tested in a crowded scene (preview now, phone later).
