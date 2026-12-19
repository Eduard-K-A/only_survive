# Balance Data — starting values

> **Status: Approved starting values** (D-062, 2026-12-13). Every number here is a playtest starting point, not a promise.
> Sources: GDD §5–7, §22.3 and workflow §4. Values marked **[C]** were filled in by Claude where the plan gave none. Approve or edit before P3.
> Once the `.tres` Resources exist (P2 task 2.5), the `.tres` files are canonical. Log every change in `docs/balance_log.md` (one variable family at a time).

## Hero (`HeroData`)

| Stat | Value | Source |
|---|---|---|
| Max HP | 100 | workflow §4 |
| ATK (base damage) | 10 | workflow §4 |
| DEF (flat damage reduction, min 1 damage taken) | 0 | workflow §4 |
| Move speed | 220 px/s | workflow §4 |
| Pickup radius | 60 px | workflow §4 |
| I-frames after hit | 0.5 s | workflow §4 |
| HP regen | 0 HP/s | [C] |
| Move speed clamp (max) | 400 px/s | [C] |
| Pickup radius clamp (max) | 240 px | [C] |
| Body radius (collision, arena edge) | 32 px | [C], added in 3.2 |

## Weapon (`WeaponData`) — one MVP weapon, original name TBD (O-002)

| Stat | Value | Source |
|---|---|---|
| Damage | = hero ATK × weapon multiplier 1.0 | [C] |
| Cooldown | 0.6 s (clamp min 0.15 s) | workflow §4 / [C] |
| Range (targeting) | 450 px | [C] |
| Projectile speed | 900 px/s | [C] |
| Pierce | 0 | [C] |
| Projectile count | 1 (spread 10° per extra projectile) | [C] |
| Projectile radius (hit size) | 10 px | [C], added in 3.3 |
| Projectiles alive at once (pool) | 200 | architecture.md |
| Projectile lifetime | 0.8 s | [C] |
| Extra Projectile damage penalty | −15% per extra projectile | [C] |

## Enemies (`EnemyData`) — values at wave 1

| | Chaser | Runner | Tank | Elite |
|---|---|---|---|---|
| HP | 20 | 12 | 80 | 6× base type |
| Speed (px/s) | 110 | 190 | 70 | base type |
| Contact damage | 8 | 6 | 15 | 1.3× base type |
| XP | 1 | 1 | 4 | 15 |
| Coin chance | 15% | 15% | 35% | 100% (3–5 coins) |
| Diamond chance | 0.5% | 0.5% | 1% | 10% |
| Item chance | 0.5% | 0.5% | 1% | 8% |
| Collision radius (px) | 28 | 22 | 44 | 1.3× base type |

All enemy values **[C]**. GDD gives only relative roles. Elite = any base type with aura + telegraph; GDD §5.2.
D-078 (approved 2026-12-15): the Elite becomes its own character with the values below; the column above applies until the Elite knight is in the game.

### Elite knight (D-078, approved 2026-12-15)

| Value | Proposed | Note |
|---|---|---|
| HP | 120 | 6× Chaser |
| Speed (px/s) | 95 | slower than Chaser, so the lunge is the threat |
| Contact damage | 12 | |
| Collision radius (px) | 36 | art is 1.4× Chaser height |
| Lunge trigger range (px) | 260 | |
| Lunge wind-up (spear raise) | 0.6 s | matches the 4-frame telegraph clip |
| Lunge speed / duration | 420 px/s for 0.35 s (~150 px) | straight line, no steering |
| Lunge damage | 1.5× contact (18) | |
| Lunge cooldown | 3.0 s | |
| XP / coins / diamond / item | 15 / 3–5 / 10 % / 8 % | unchanged rewards |
| Spawn | elite roll as today (0 % waves 1–3, 2 % at wave 4, +1 %/wave, max 10 %) | spawn telegraph 0.8 s, purple aura |

### Boss (D-079, approved 2026-12-15)

| Value | Proposed | Note |
|---|---|---|
| When | start of the last wave of each biome (waves 3, 6, 9, ...) | one at a time |
| HP | 1500 at wave 3, then the normal wave HP scaling | about 60 s with a mid build |
| Speed (px/s) | 60 | |
| Contact damage | 25 | |
| Collision radius (px) | 90 | 512 px art |
| Chain slam | 1.0 s telegraph circle (radius 160) at the hero's position, 40 damage | every 4 s |
| Charge | 0.8 s telegraph line, then 380 px/s for 0.6 s, 30 damage | every 7 s |
| Phase 2 | below 50 % HP: attack cooldowns ×0.7, phase-change clip 0.8 s (invulnerable) | |
| During the boss | common spawn rate ×0.5; wave timer holds at 0 until the boss dies | |
| Rewards | 50 XP, 20 coins, 2 diamonds, 1 guaranteed item | |
| HUD | boss HP bar at the top of the screen | |

## Waves (`WaveConfig`)

| Parameter | Rule | Source |
|---|---|---|
| Active duration | 45 s | locked |
| Transition | 1.5 s, non-blocking | D-021 |
| Spawn interval | 1.0 s at wave 1, ×0.92 per wave, clamp min 0.25 s | [C] |
| Spawn batch | 1 (waves 1–3), 2 (4–6), 3 (7+) | [C] |
| Live enemy cap | 40 + 10 × (wave − 1), clamp 150 | [C] / D-043 |
| Min spawn distance | 600 px from player, off-screen ring (screen corner + 64 px margin) | [C] |
| HP scaling | × (1 + 0.12 × (wave − 1)) | [C] |
| Damage scaling | × (1 + 0.08 × (wave − 1)) | [C] |
| Elite chance per spawn | 0% waves 1–3; 2% wave 4; +1% per wave; clamp 10% | [C] |

**Mix weights (Chaser / Runner / Tank):** waves 1–2: 100/0/0 · wave 3: 80/20/0 · waves 4–6: 60/25/15 · waves 7+: 50/30/20. **[C]**

## Controls (`ControlsConfig`) and arena, roadmap 3.2

| Value | Value | Source |
|---|---|---|
| Joystick radius | 160 px at 1080 wide | [C], approved 2026-12-14 |
| Dead zone | 15% of radius | [C], approved 2026-12-14 |
| Joystick touch zone | Bottom 40% of the safe area (floating, D-020) | [C], approved 2026-12-14 |
| `joystick_size` setting range | 0.75–1.5 × radius | [C], approved 2026-12-14 |
| Arena | 3000 × 3000 px, solid edges | [C], approved 2026-12-14 |
| Arena border band | 294 px drawn past each edge (70 % of a 420 px strip); the camera may show it, the hero may not; strips overlap 48 px | art plan §8a, approved 2026-12-19 |
| Camera | Instant follow, clamped to arena edges | [C], approved 2026-12-14 |

## Combat feedback (`BalanceConfig`), roadmap 3.3/3.4

| Value | Value | Source |
|---|---|---|
| Enemy hit flash | 0.08 s, white | [C], approved 2026-12-14 |
| Hero hurt flash | Red tint for the i-frame time (0.5 s) | [C], approved 2026-12-14 |
| Elite telegraph | Warning circle at the spawn point for 0.8 s | [C], approved 2026-12-14 |
| Elite aura | Pulsing ring at the elite radius (1.3× base) | [C], approved 2026-12-14 |
| Death → leave run | 1.0 s | [C], approved 2026-12-14 |
| Toasts | 2.0 s (rare drop 3.0 s), 0.3 s fade, max 3 queued, rare never dropped | [C], approved 2026-12-14 |
| Biomes (graybox) | 40 props per wave, kept 200 px from the hero; 0.5 s floor cross-fade; order Jungle → Pyramid → Graveyard → Tundra (waves 10-12, added 2026-12-20, D-083) | [C], approved 2026-12-14 |
| Wave banner | 1.5 s on screen, last 0.4 s fading; top centre, 64 px | [C], approved 2026-12-14 |
| Low-HP warning | HUD HP number turns to a warning below 25% of max HP | [C] |
| Death-clip slots | 2 per live-enemy slot; when all are busy a death plays no clip | [C] |

## Pickups (`BalanceConfig`), roadmap 3.6

| Value | Value | Source |
|---|---|---|
| Magnet fly speed | 900 px/s, +1800 px/s² while flying | [C], approved 2026-12-14 |
| Pickup size | 12 px (XP gem blue diamond, coin gold circle) | [C], approved 2026-12-14 |
| Pickup lifetime | None, until collected or run end | [C], approved 2026-12-14 |
| Pickups alive at once | 300; when full, new XP merges into the oldest gem | architecture.md, approved 2026-12-14 |
| Pickup sprites (A-027/A-028) | Drawn height on screen: XP 28 / 36 / 46 px, coin 34, item common 40, rare 48, epic 58. Collision size stays 12 px | Art preview, approved 2026-12-19 |
| XP sprite size by amount | 1 = small, 2-9 = medium, 10+ = large (a merged gem grows) | [C], approved 2026-12-19 |
| Pickup animation | idle 8 fps loop (phase offset per pickup), land 3 frames at 12 fps on drop, magnet 2 frames at 12 fps while flying | Art plan §5, approved 2026-12-19 |

### Combat effects (A-030), wired 2026-12-19
| Value | Value | Source |
|---|---|---|
| Effect size on screen (longest side) | bolt 56 px, muzzle 56, impact 96, hit spark 44, death dust 96 (Boss x2), heal 128, level-up 256, rare sparkle 80; warning rings 2.3 x the danger radius; biome wipe covers the screen | Art plan §5 |
| Timing | 15 fps; level-up, heal and biome wipe 12 fps; warning rings follow their wind-up (0..1) | Art plan §5 |
| Effects alive at once | 160 per layer; extra ones are skipped | roadmap 7.2 |
| When | muzzle per volley; hit spark per bolt hit; impact when a bolt is spent; death dust per kill; rare sparkle on a rare+ item drop; heal on a heart; level-up after the pick; biome wipe on a biome change (off with reduced motion); rings for elite and Boss spawns, the elite lunge and the Boss slam | [C] |

### Healing pickup (D-067), approved 2026-12-19
Kept rare so survival never depends on luck (GDD: "avoid making survival depend on random healing").

| Value | Proposed | Why |
|---|---|---|
| Heal amount | 20 HP (20 % of base max HP), never above max HP | Same as the Vitality pick heal; one heart is a top-up, not a rescue |
| Drop chance | 1.5 % per common enemy kill (Chaser, Runner, Tank); 25 % per Elite kill; Boss always drops 1 | About 2-4 hearts per 45 s wave at wave 5 kill rates; elites and the boss reward the risk |
| Only when hurt | Rolls only while the hero is below 90 % HP | No wasted hearts at full health |
| On the ground at once | At most 3; extra rolls are skipped | Stops healing stockpiles |
| Magnet | Same as XP (900 px/s, +1800 px/s²) | One rule for all pickups |
| Collected at full HP | Not picked up; it stays on the ground | So it is there when needed |
| Flag | `healing_pickup_enabled` turns on with these values | D-067 |

## XP curve

`xp_required(level) = round(5 × 1.25^(level − 1))`, from GDD §6.2 and workflow §4.
Target: first level-up at about 15–20 s and about 8–10 levels by wave 6. Verify with the simulator in P7.

## In-run upgrades (`UpgradeData`), GDD §6.4

Each level-up offers 3 cards (`BalanceConfig.level_up_offer_size`).

| Upgrade | Effect per stack | Max stacks |
|---|---|---|
| Sharp Edge | +10% damage | 5 |
| Rapid Fire | +8% attack speed (cooldown ÷ 1.08) | 5 |
| Quick Feet | +5% move speed | 5 |
| Vitality | +20 max HP, heal 20 on pick | 5 |
| Armor | +1 DEF **[C]** | 5 |
| Magnet | +20% pickup radius | 5 |
| Extra Projectile | +1 projectile (see weapon penalty) | 3 |
| Regeneration | +0.5 HP/s **[C]** | 5 |

If fewer than 3 eligible upgrades remain, the fallback card is **"Patch Up": heal 30 HP**, with unlimited stacks. **[C]**

## Permanent upgrades (`PermanentUpgradeData`), GDD §7.2

| Upgrade | Effect per level | Max level |
|---|---|---|
| Starting Health | +5 HP | 20 |
| Starting Damage | +3% | 20 |
| Movement Speed | +1.5% | 15 |
| XP Gain | +2.5% | 15 |
| Coin Gain | +2.5% | 15 |

Cost: `cost(level) = round_to_5(20 × (1 + level)^1.6)`. Level here is the current level, so the first purchase costs 20 and the second 60. **[C]** for base 20 and exponent 1.6.
Target: first purchase after 2–3 runs (workflow §9.1).

## Boss in data (`EnemyData` + `BossData`, `enemy_boss.tres`)
Implements "Boss (D-079, approved 2026-12-15)" above. Base HP 1210 gives 1500 at wave 3 with the
normal wave scaling; other damage values are wave-1 values scaled like contact damage. Slam and
charge trigger by range (slam within 280 px, charge 280-700 px) and each keeps its own cooldown.
The walk clip plays at 0.3 speed so the feet do not slide at 60 px/s.

## Rewards (`RewardTable`)

| Reward | Value | Source |
|---|---|---|
| Wave-clear coins | 8–15 (uniform, seeded) | GDD §22.3 |
| Wave-clear diamonds | 1 on every 3rd wave (biome completion) | GDD §22.3 / [C] |
| Wave-clear item chance | 15% | GDD §22.3 |
| Item rarity weights | Common 75 / Rare 22 / Epic 3 | [C] |
| Salvage (duplicate) coins | 5 / 15 / 40 | D-033 / [C] |
| Coin pickup value | 1 | [C] |

## Score

`kills×10 + waves_completed×100 + survival_seconds×2 + coins_collected×5`, per D-027.

## UI kit (`UiKitConfig`, `resources/ui/ui_kit.tres`), A-033

| Value | Number | Note |
|---|---|---|
| Frame export scale | panel and card 0.6, buttons 0.58, bar 0.25 | `tools/art/export_ui.py` |
| 9-slice margin (game px) | panel 34, card 36, button 35, bar 11 | |
| Content padding inside a frame | 14 px | |
| HP bar | 360 × 36 px | narrower than the 420 px in the review, to keep the wave text clear |
| XP bar height | 24 px | full width minus side margins |
| Boss bar | 760 × 32 px | |
| Bar fill inset | 7 px | the fill sits inside the inked rim |
| HUD shade | Ink Black at 50 % → clear over 300 px | replaces the solid strip |
| Overlay scrim | Ink Black at 70 % | Level-up, Pause |
| Level-up card | 260 px tall (× text size), icon 112 px | rarity rim colours from art bible §7 |
| Currency icons | 56 px | from the pickup art |
| Camp upgrade icons | 96 px | |
| Primary tint | #F2B27A | warms Play, Resume, Confirm, Run Again |

## UI kit v2 (`UiKitConfig`, `resources/ui/ui_kit_v2.tres`), A-041

Art is exported at 50 % of the 2x cuts (`tools/art/ui_v2_export.py`), so texture px = game px at 1080 wide.
9-slice margins are left, top, right, bottom in game px (handoff §4).

| Value | Number | Note |
|---|---|---|
| Iron and stone panel | 64 all sides | content padding 48 |
| Tall card | 40, 120, 40, 120 | |
| Wide card | 250, 40, 40, 40 | arrow tip and icon socket (centre 172 px) stay in the fixed left part |
| Level-up wide card | 300 px tall (× text size), rarity rim line 4 px inset 22 px; selected 7 px with an 18 px glow | TAKE IT 150 px tall |
| Buttons (primary, secondary) | 72, 56, 72, 56 | primary uses its own lantern-rim art, no tint |
| Bar frame | 40, 20, 40, 20 | fill inset 16 px |
| HP and XP bars | 64 px tall | width fills the row left of the pause knob (136 px) |
| Boss bar | full width × 56 px | under the chip row |
| HUD chips | 88 px tall: coins 340, time 200, wave 230 wide | |
| Low-HP edge glow | 90 px band, HP red at up to 55 % | pulses with the HP warning |
| Wave banner | parchment label 330 px under the safe top | |
| Toast | chained frame, bottom 560 px above the safe bottom | over the joystick zone |
| Joystick | v2 base and knob art at 85 % opacity | |
| Tab, chip, toggle track | 48, 40, 48, 40 | |
| Toast | 140, 40, 40, 40 | parchment tag in the fixed left part |
| Parchment label | 80, 40, 80, 40 | |
| Socket | 48 all sides | |
| Content padding inside a frame | 8 px | on top of half the margin; 4 camp buttons must fit in one row |
| Long rails with chips (tabs, toggle, wide card) | tile the middle, do not stretch | inspector note |
| Camp | forest ground under Ink Black at 60 %; hero 1.6× in a 560 px lantern glow (#E67A2E at 35 %) | knobs 120 px, chips 88 px, badge 72 px, best-run panel 170 px tall |
| Shop card | wide card 230 px tall (× text size), BUY 300 × 120 px bottom right; maxed rows at 60 % opacity | price in HP red when you cannot afford it |
| Gear | slot sockets 180 px with a 130 px item icon, hero 300 px, bag 4 columns, item detail card 360 px | |
| Settings | tabs 110 px tall, toggles 240 × 110 px, sliders 480 px wide with an 80 px knob | |
| Pause | iron panel 760 px, upgrade sockets 112 px in 5 columns, buttons under the panel | Return to camp in HP red |
| Results | wave on parchment, score panel, NEW badge 64 px, banked chips 88 px tall | |
| Tutorial | hint on parchment, side margins 110 px, step dots 12 px radius 44 px apart, Skip 340 × 110 px | |
| Minimum touch target | 96 px | text-size tabs draw at 87 px with a 96 px hit area |

## Balance targets (evaluate in P7 with `tools/sim_run.gd`)

| Metric | Target |
|---|---|
| First level-up | 15–20 s |
| New player death wave | 4–6 |
| Experienced player (several permanent upgrades) | 9–12+ |
| Coins per average run | about 60–120, so the first permanent purchase comes after 2–3 runs |
| Upgrade pick rate | No upgrade picked under 5% or over 30% of the time |
