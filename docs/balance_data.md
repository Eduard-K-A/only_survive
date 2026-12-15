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

### Speedster (Proposed, D-076; GDD §5.2.1)

All values **[C]**. Not in a `.tres` yet: the burst values need new `EnemyData` fields (code change).

| Stat | Value | Why |
|---|---|---|
| HP | 10 | One base hero hit (ATK 10) kills it unscaled; 2 hits by wave 5 scaling (×1.48). Fragile, so the dart is the threat |
| Cruise speed (stalk) | 90 px/s | Slower than Chaser (110), so the hero (220) can always open space between darts |
| Contact damage | 7 | Between Runner (6) and Chaser (8); it hits less often, so a dart lands with weight but no spike |
| XP | 2 | Harder to hit than Chaser/Runner (1) and much less tanky than Tank (4) |
| Coin / diamond / item chance | 15% / 0.5% / 0.5% | Same as the other small enemies; no farming incentive |
| Collision radius | 20 px | Smallest body (Runner 22), matching the low, small silhouette |
| Dart trigger range | 380 px | Inside weapon range (450), so the player usually sees it before it darts |
| Wind-up (telegraph) | 0.4 s | Above typical mobile reaction time (~0.25 s) with margin; elite telegraph is 0.8 s for comparison |
| Dart speed | 450 px/s | Above the hero speed clamp (400), so running straight away never escapes it |
| Dart duration | 0.35 s (≈158 px) | Long enough to cross the gap, short enough that one sidestep (≥ 1 body width) dodges it |
| Recover | 0.5 s | Clear punish window: about 1 weapon cooldown (0.6 s) |
| Dart cooldown | 2.0 s (from dart start) | At most one dart every ~2 s each, so a group of 3–4 does not chain into unavoidable damage |
| Elite | Standard elite rules (6× HP, 1.3× damage/radius) | No special case; see open question in D-076 |

## Waves (`WaveConfig`)

| Parameter | Rule | Source |
|---|---|---|
| Active duration | 45 s | locked |
| Transition | 1.5 s, non-blocking | D-021 |
| Spawn interval | 1.0 s at wave 1, ×0.92 per wave, clamp min 0.25 s | [C] |
| Spawn batch | 1 (waves 1–3), 2 (4–6), 3 (7+) | [C] |
| Live enemy cap | 40 + 10 × (wave − 1), clamp 150 | [C] / D-043 |
| Min spawn distance | 600 px from player, off-screen ring | [C] |
| HP scaling | × (1 + 0.12 × (wave − 1)) | [C] |
| Damage scaling | × (1 + 0.08 × (wave − 1)) | [C] |
| Elite chance per spawn | 0% waves 1–3; 2% wave 4; +1% per wave; clamp 10% | [C] |

**Mix weights (Chaser / Runner / Tank):** waves 1–2: 100/0/0 · wave 3: 80/20/0 · waves 4–6: 60/25/15 · waves 7+: 50/30/20. **[C]**

**Proposed with Speedster (D-076), Chaser / Runner / Tank / Speedster:** waves 1–2: 100/0/0/0 · wave 3: 80/20/0/0 · wave 4: 60/25/15/0 · waves 5–6: 55/20/15/10 · waves 7+: 40/25/20/15. **[C]** The wave table needs a new band `from_wave = 5`; the other bands get `speedster: 0`. Not applied until D-076 is approved.

## Controls (`ControlsConfig`) and arena, roadmap 3.2

| Value | Value | Source |
|---|---|---|
| Joystick radius | 160 px at 1080 wide | [C], approved 2026-12-14 |
| Dead zone | 15% of radius | [C], approved 2026-12-14 |
| Joystick touch zone | Bottom 40% of the safe area (floating, D-020) | [C], approved 2026-12-14 |
| `joystick_size` setting range | 0.75–1.5 × radius | [C], approved 2026-12-14 |
| Arena | 3000 × 3000 px, solid edges | [C], approved 2026-12-14 |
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
| Biomes (graybox) | 40 props per wave, kept 200 px from the hero; 0.5 s floor cross-fade; order Jungle → Pyramid → Graveyard | [C], approved 2026-12-14 |
| Wave banner | 1.5 s on screen, last 0.4 s fading; top centre, 64 px | [C], approved 2026-12-14 |

## Pickups (`BalanceConfig`), roadmap 3.6

| Value | Value | Source |
|---|---|---|
| Magnet fly speed | 900 px/s, +1800 px/s² while flying | [C], approved 2026-12-14 |
| Pickup size | 12 px (XP gem blue diamond, coin gold circle) | [C], approved 2026-12-14 |
| Pickup lifetime | None, until collected or run end | [C], approved 2026-12-14 |
| Pickups alive at once | 300; when full, new XP merges into the oldest gem | architecture.md, approved 2026-12-14 |

## XP curve

`xp_required(level) = round(5 × 1.25^(level − 1))`, from GDD §6.2 and workflow §4.
Target: first level-up at about 15–20 s and about 8–10 levels by wave 6. Verify with the simulator in P7.

## In-run upgrades (`UpgradeData`), GDD §6.4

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

## Balance targets (evaluate in P7 with `tools/sim_run.gd`)

| Metric | Target |
|---|---|
| First level-up | 15–20 s |
| New player death wave | 4–6 |
| Experienced player (several permanent upgrades) | 9–12+ |
| Coins per average run | about 60–120, so the first permanent purchase comes after 2–3 runs |
| Upgrade pick rate | No upgrade picked under 5% or over 30% of the time |
