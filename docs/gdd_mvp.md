# GDD — MVP v2.0 (source of truth for gameplay)

> Split from PROJECT_HANDOFF.md Part C. Locked decisions in **docs/decisions.md** override anything here marked open, recommended or TBD. Numbers live in **docs/balance_data.md**.


**SURVIVORS-LIKE  
MOBILE GAME**

**GAME DESIGN DOCUMENT**

Portrait • Single-player • Endless survival • Brotato-inspired visual direction


*Visual concept sheet — illustrative direction, not final production UI.*

Version 1.0 • MVP planning baseline • 28 November 2026

## Document Control

| **Field**             | **Details**                                                                                            |
|-----------------------|--------------------------------------------------------------------------------------------------------|
| Working title         | TBD — original title to be selected                                                                    |
| Document type         | Game Design Document (GDD) + MVP production specification                                              |
| Target platforms      | Android (Google Play) and iOS (Apple App Store)                                                        |
| Orientation           | Portrait                                                                                               |
| Genre                 | Single-player survival roguelite / survivors-like                                                      |
| Primary reference     | Brotato-style readability, compact arena combat, chunky hand-drawn cartoon art; original assets and UI |
| Engine recommendation | Godot 4 for 2D; Unity is an alternative if commercial SDK integrations become a major requirement      |
| Scope                 | Offline-first MVP with local save data                                                                 |
| Status                | Draft for scope lock and implementation planning                                                       |

### How to use this document

This document separates the agreed concept from recommended MVP decisions and future expansion. The MVP should be implemented against the acceptance criteria in Section 20. Any feature not explicitly included in the MVP scope should be treated as post-MVP unless the team deliberately revises this document.

## Contents

- 1\. High concept and design pillars

- 2\. Player experience and core loop

- 3\. Gameplay rules and run structure

- 4\. Controls and mobile UX

- 5\. Combat, enemies, and spawning

- 6\. XP, upgrades, and build progression

- 7\. Coins and meta progression

- 8\. Biomes and visual progression

- 9\. Screen inventory and UI specifications

- 10\. Art direction and style guide

- 11\. Audio and feedback

- 12\. Technical architecture

- 13\. Save data and economy

- 14\. MVP scope and feature priorities

- 15\. Production roadmap

- 16\. QA, performance, and device testing

- 17\. Publishing and release checklist

- 18\. Risks and mitigations

- 19\. Post-MVP roadmap

- 20\. MVP acceptance criteria

## 1. High Concept and Design Pillars

### 1.1 High concept

A single-player mobile survival roguelite in which the player controls a small hero in a top-down battlefield, survives increasingly dense monster hordes, collects experience and coins, chooses randomized upgrades during a run, and spends banked coins on permanent improvements between runs.

### 1.2 Player fantasy

The player should feel like a tiny, scrappy hero becoming a powerful monster-clearing machine. Early play is tense and readable; later play is chaotic but still understandable. Each run should produce a different combination of upgrades and a clear reason to try again.

### 1.3 Design pillars

| **Pillar**             | **Design requirement**                                                                  |
|------------------------|-----------------------------------------------------------------------------------------|
| Readable chaos         | Enemies, player, projectiles, XP, and coins remain distinguishable during dense combat. |
| Fast decisions         | Level-up choices pause combat and present three understandable options.                 |
| Short-session friendly | A wave lasts 45 seconds; the player can make progress in a few minutes.                 |
| Run variety            | Randomized upgrade offers create different builds each run.                             |
| Persistent motivation  | Coins and permanent upgrades make failed runs contribute to future progress.            |
| Mobile-first           | Portrait layout, one-thumb movement, large touch targets, and automatic attacks.        |
| Expandable content     | Enemies, upgrades, biomes, and weapons are data-driven rather than hardcoded.           |

### 1.4 Genre and reference boundaries

The game takes inspiration from the broad survivors-like genre and the readable, chunky, cartoon presentation associated with Brotato. It must use original characters, enemy designs, UI assets, names, animations, sound, and level layouts. The goal is to reproduce the genre's clarity and pacing—not copy specific copyrighted assets or exact screen compositions.

### 1.5 Target audience

- Players who enjoy short, replayable action sessions and incremental progression.

- Casual-to-midcore mobile players comfortable with top-down movement and automatic combat.

- Players motivated by score chasing, unlocks, and gradually stronger builds.

### 1.6 MVP success signals

- A new player can understand movement, combat, XP, and level-up choices within the first two waves.

- The player can complete a full run loop: start → survive → level up → die → bank coins → purchase upgrade → restart.

- No major input, save, or performance issue blocks play on supported test devices.

- Playtesters voluntarily start another run after the first death.

## 2. Player Experience and Core Loop

### 2.1 Core loop


*Main menu concept*

The persistent hub provides Play, Upgrades, Stats, and Settings. The first MVP may place the permanent-upgrade shop inside the Upgrades screen rather than maintain a separate cosmetic shop.

### 2.2 Run loop

| **Stage**        | **Player activity**      | **System response**                                                 |
|------------------|--------------------------|---------------------------------------------------------------------|
| Start            | Tap Play                 | Create a fresh run state; load selected hero and permanent bonuses. |
| Survive          | Move and avoid enemies   | Spawn enemies, resolve collision and attacks, update timer.         |
| Fight            | Automatic weapon attacks | Target nearest eligible enemy; apply damage and hit feedback.       |
| Collect          | Move over XP and coins   | XP advances run level; coins add to run wallet.                     |
| Choose           | Select 1 of 3 upgrades   | Pause gameplay, apply upgrade, resume.                              |
| Wave transition  | Survive 45 seconds       | Advance wave; every third completed wave changes biome.             |
| Death            | Health reaches zero      | Stop gameplay and show run results.                                 |
| Meta progression | Spend banked coins       | Purchase permanent upgrades and save profile.                       |
| Repeat           | Start another run        | Use updated permanent stats.                                        |

### 2.3 Session structure

The game is endless by default. There is no mandatory final boss or victory condition in the MVP. The primary objective is to survive as long as possible and improve the best wave, survival time, and score.

### 2.4 MVP run pacing

| **Time / wave** | **Intended experience**                                                                                   |
|-----------------|-----------------------------------------------------------------------------------------------------------|
| Waves 1–3       | Forgiving onboarding; basic enemy composition; time to collect XP and establish a build.                  |
| Waves 4–6       | Introduce stronger enemy variants and meaningful crowd pressure; first biome transition occurs at Wave 4. |
| Waves 7+        | Increase density and elite probability gradually; challenge should grow without abrupt stat spikes.       |

A wave is 45 seconds of active gameplay. A 3-wave biome segment is 135 seconds (2 minutes 15 seconds) of active time. Level-up selection pauses the run timer and enemy simulation.

## 3. Gameplay Rules and Run Structure

### 3.1 MVP rules

- Single player; offline-first.

- Portrait orientation only for MVP.

- The player moves with a virtual joystick.

- The primary weapon attacks automatically.

- Enemies spawn continuously during active waves.

- Enemy kills grant XP; enemies may drop coins.

- XP level-ups pause the game and offer three choices.

- Each wave lasts 45 active seconds.

- Biome theme changes after every three completed waves.

- The run ends when player health reaches zero.

- Run coins are banked on death; temporary run upgrades reset.

### 3.2 Wave state machine

| **State**       | **Entry condition**  | **Exit condition**                           |
|-----------------|----------------------|----------------------------------------------|
| RUN_START       | Player taps Play     | Run initialized and player spawned           |
| WAVE_ACTIVE     | Wave begins          | Timer reaches 0 or player dies               |
| LEVEL_UP        | XP threshold reached | Player chooses one upgrade                   |
| WAVE_TRANSITION | Wave timer reaches 0 | Brief transition completes; next wave begins |
| PLAYER_DEAD     | Player HP \<= 0      | Results screen shown                         |
| RESULTS         | Run data calculated  | Player taps Home or Play Again               |

### 3.3 Timer behavior

Recommended rule: wave timer counts only active gameplay time. It pauses during level-up choice, pause menu, and any required transition. This avoids penalizing the player for making upgrade decisions or using menus.

### 3.4 Wave completion

At 45 seconds, briefly show a wave-complete banner and summary. The next wave starts automatically after a short transition (recommended 1.5–2.0 seconds). Avoid a required Continue tap in the MVP because it interrupts the survival rhythm. A Continue button may be retained as an accessibility or pause option if playtests show it is needed.

### 3.5 Score

Use a transparent score formula for the MVP. Recommended initial formula: score = enemies_killed × 10 + waves_completed × 100 + survival_seconds × 2 + coins_collected × 5. Treat the formula as tunable data; it is not a competitive ranking system. Display component stats on the results screen.

### 3.6 Death and restart

When HP reaches zero, stop enemy spawning and movement, finalize the run, bank run coins, update best records, save the profile, and display results. Play Again starts a new run without returning to the main menu; Home returns to the persistent hub.

## 4. Controls and Mobile UX

### 4.1 Orientation and layout

Portrait is the locked MVP orientation. Keep the main combat arena in the central area, status HUD near the top, and movement joystick in the lower-left. Keep important pickups and the player away from the visual overlap of UI controls.

### 4.2 Control scheme

| **Input**        | **Behavior**                                                             |
|------------------|--------------------------------------------------------------------------|
| Virtual joystick | Analog movement in 8 directions; dead zone and sensitivity configurable. |
| Automatic attack | Select a valid target and attack based on weapon cooldown.               |
| Pause button     | Opens pause overlay; freezes gameplay and wave timer.                    |
| Upgrade card tap | Selects one level-up choice and resumes gameplay.                        |
| Pickup contact   | Automatically collects XP, coins, and eligible pickups.                  |

### 4.3 Touch target guidelines

- Use large interactive controls; target approximately 48 dp or larger where practical.

- Keep pause and important buttons clear of device cutouts and system gestures.

- Do not require precise tapping on moving enemies.

- Avoid placing essential UI at the extreme bottom edge.

- Support safe-area insets on iPhones with notches and dynamic islands.

### 4.4 Accessibility and readability

- Provide an option to reduce or disable damage numbers.

- Use icon + label or icon + shape; do not rely on color alone.

- Maintain strong contrast between player, enemies, pickups, and terrain.

- Offer sound, music, and vibration toggles.

- Keep text readable on small phones; avoid overly decorative fonts for body text.

## 5. Combat, Enemies, and Spawning

### 5.1 Combat model

MVP combat uses one automatically firing weapon. The weapon selects the nearest eligible enemy within its targeting rules, fires a projectile or performs a simple attack, and applies damage on hit. Keep targeting and weapon behavior separate from player movement.

### 5.2 Enemy archetypes

| **Enemy** | **Role**          | **MVP behavior**                                                  | **Suggested tuning**                          |
|-----------|-------------------|-------------------------------------------------------------------|-----------------------------------------------|
| Chaser    | Basic pressure    | Moves directly toward player; low health and damage.              | Common; baseline speed and HP.                |
| Runner    | Movement pressure | Fast, low-health enemy; closes distance quickly.                  | Spawn in small groups; avoid excessive speed. |
| Tank      | Space control     | Slow, high-health enemy that obstructs movement.                  | Lower spawn frequency; clear silhouette.      |
| Speedster | Burst pressure    | Small horned beast; creeps in, then darts at the player in short bursts. | From wave 5; see §5.2.1. Proposed (D-076). |
| Elite     | Reward threat     | Stronger variant with increased stats and guaranteed coin reward. | Rare; telegraph its stronger status.          |

#### 5.2.1 Speedster (Proposed, D-076)

**Role.** Fast melee rusher that attacks in bursts. The Chaser is steady pressure and the Runner is constant speed. The Speedster is a timing threat: it is slow most of the time, then fast for a moment.

**Look.** Horned skull-beast on four legs, low to the ground, red eyes (art_bible §4b, approved run/hit/death art).

**Behaviour (state loop):**
1. **Stalk:** moves straight at the player at a low cruise speed, like a slow Chaser.
2. **Wind-up (telegraph):** inside trigger range, it stops, crouches and its eyes flare. Readable for 0.4 s. The dart direction locks at the end of the wind-up, aimed at where the player is then.
3. **Dart:** a straight line at high speed for a fixed time. It does not steer during the dart. Contact during the dart does normal contact damage.
4. **Recover:** a short stop after the dart (it is vulnerable here), then back to Stalk. Darts cannot repeat until the cooldown ends.

Pooled like the other enemies. It needs no pathfinding: the dart is a fixed-direction move inside the existing step.

**Counterplay.** Watch for the crouch and eye flare, then step sideways when the dart starts. Running straight away loses, because dart speed is above the hero speed clamp. Recover is the punish window. One base hit (ATK 10) kills an unscaled Speedster; with wave-5 HP scaling it takes two, so damage upgrades handle it well. Pierce and multishot help against groups.

**Waves and biomes.** None in Jungle (waves 1–3), so players learn Chaser, Runner and Tank first. It first appears at wave 5 (Pyramid/Desert, the second wave of the biome after Tank arrives at wave 4) at a low weight. A little more often in Graveyard and later (wave 7+). Its numbers and weights are in balance_data.md, Enemies and Waves.

**Compared with Chaser and Runner:**

| | Chaser | Runner | Speedster |
|---|---|---|---|
| Movement | Constant, medium | Constant, fast | Slow stalk, then a very fast straight dart |
| Threat | Mass and body-blocking | Closes gaps and flanks | Burst damage that rewards timing |
| Readability | Always approaching | Always fast | Telegraph (crouch + eye flare) before each dart |
| Counter | Kite and shoot | Keep moving, kill early | Sidestep the dart, punish during recover |

### 5.3 Enemy behavior

- Use simple steering toward the player for MVP; avoid complex pathfinding unless arena obstacles require it.

- Use collision layers/masks to keep player, enemy, projectile, pickup, and world interactions explicit.

- Enemy attack should have readable contact/damage feedback.

- Enemies should not spawn directly on top of the player; enforce a minimum spawn distance and screen-edge/visibility rules.

### 5.4 Spawn system

Use a centralized EnemySpawner driven by wave configuration. Spawn around the playable boundary or outside the immediate player safety radius. Increase spawn rate gradually and cap simultaneous enemies based on device performance.

| **Parameter**  | **MVP rule**                                                                            |
|----------------|-----------------------------------------------------------------------------------------|
| Spawn interval | Decreases gradually by wave; clamp to a safe minimum.                                   |
| Enemy mix      | Start with Chaser; add Runner and Tank based on wave bands; Speedster from wave 5 (D-076). |
| Spawn distance | Never spawn within a minimum radius of the player.                                      |
| Enemy cap      | Set a device-tested maximum; recycle or despawn distant low-priority enemies if needed. |
| Elite chance   | Low in early waves; increases slowly after the first biome.                             |

### 5.5 Damage and survivability

Player damage should include a brief invulnerability window after being hit to prevent rapid repeated collision damage. Use a short flash or outline effect to communicate the hit. Tune the duration through playtesting rather than relying on a fixed genre assumption.

### 5.6 Drop rules

| **Drop**           | **Rule**                                                                    |
|--------------------|-----------------------------------------------------------------------------|
| XP gem             | Guaranteed or highly reliable from enemy death; XP value may vary by enemy. |
| Coin               | Chance-based for common enemies; guaranteed for elite enemies.              |
| Healing pickup     | Rare, optional MVP pickup; avoid making survival depend on random healing.  |
| Temporary power-up | Can be deferred; prioritize XP and coins first.                             |

## 6. XP, Upgrades, and Build Progression

### 6.1 XP and leveling

XP is a run-only resource. Collecting XP fills the current experience threshold. When the threshold is reached, pause the game and show three upgrade cards. After selection, resume gameplay.

### 6.2 XP curve

Use a data-driven level threshold. Recommended starting model: XP_required(level) = round(base_XP × growth_factor^(level−1)), with base_XP and growth_factor tuned through playtests. A linear or piecewise curve is also acceptable for the MVP if it is easier to balance. Avoid hardcoding thresholds into UI scripts.

### 6.3 Upgrade choice generation

1.  Build a candidate pool from upgrades that are unlocked and below their stack cap.

2.  Apply rarity weights if rarity is enabled.

3.  Avoid duplicate cards in the same choice set unless duplicates intentionally represent stack upgrades.

4.  Select three distinct eligible upgrades; if fewer than three remain, use a fallback or offer fewer cards.

5.  Pause the game while the choice is open.

6.  Apply the chosen upgrade to the run stat model, update UI, and resume.

### 6.4 MVP in-run upgrade pool

| **Upgrade**      | **Suggested initial effect**                          | **Max stacks** |
|------------------|-------------------------------------------------------|----------------|
| Sharp Edge       | +10% weapon damage                                    | 5              |
| Rapid Fire       | +8% attack speed                                      | 5              |
| Quick Feet       | +5% movement speed                                    | 5              |
| Vitality         | +20 max HP; heal a small amount on selection          | 5              |
| Armor            | Reduce incoming damage by a small flat amount         | 5              |
| Magnet           | +20% pickup radius                                    | 5              |
| Extra Projectile | +1 projectile; reduce per-projectile damage if needed | 3              |
| Regeneration     | Recover a small amount of HP over time                | 5              |

All numerical values are starting points for balance tests, not final guarantees. Define upgrade effects in resource data and apply them through a stat aggregation layer.

### 6.5 Upgrade rarity

Rarity is optional for MVP. If included, use a small set such as Common, Rare, and Epic with restrained color accents. Rarity should communicate value but should not make basic build choices impossible. Do not add rerolls or banishes until the core choice system is stable.

### 6.6 Stat aggregation

Use a single RunStats or StatAggregator service. Base character stats, permanent bonuses, and run upgrades contribute modifiers. Avoid having individual upgrade scripts directly overwrite the player's final stats.

| **Stat**       | **Recommended aggregation**                                              |
|----------------|--------------------------------------------------------------------------|
| Damage         | Base damage × additive/multiplicative modifiers                          |
| Attack speed   | Base cooldown adjusted by attack-speed modifiers; clamp minimum cooldown |
| Movement speed | Base speed × modifiers; clamp maximum                                    |
| Max HP         | Base HP + flat bonuses; preserve or proportionally adjust current HP     |
| Armor          | Flat or percentage reduction with a defined cap                          |
| Pickup radius  | Base radius × modifiers; clamp maximum                                   |

## 7. Coins and Meta Progression

### 7.1 Currency lifecycle

Coins collected during a run are temporary until the run ends. On death, the run wallet is added to the persistent profile wallet and saved. For MVP, coins are not lost on death. This creates positive progression and reduces frustration

### 7.2 Permanent upgrade shop

The Upgrades screen doubles as the permanent upgrade shop in the MVP. A separate cosmetic shop is out of scope. Each upgrade has a level, maximum level, cost curve, and effect

| **Permanent upgrade** | **Suggested effect**                    | **Max level** |
|-----------------------|-----------------------------------------|---------------|
| Starting Health       | +5 or +10 starting HP per level         | 20            |
| Starting Damage       | +2–4% starting damage per level         | 20            |
| Movement Speed        | +1–2% starting movement speed per level | 15            |
| XP Gain               | +2–3% XP gain per level                 | 15            |
| Coin Gain             | +2–3% coin gain per level               | 15            |

Keep permanent bonuses modest. Run-specific choices should remain the main source of power so each run still requires active decisions.

### 7.3 Cost curve

Recommended cost model: cost(level) = base_cost × (1 + level)^exponent, rounded to a readable coin amount. Tune costs so early purchases are attainable after a few runs and later levels require more play. Display the next level's effect and cost before purchase

### 7.4 Economy safeguards

- Prevent purchases when wallet \< cost.

- Deduct currency and apply the upgrade as one logical operation.

- Save after a successful purchase.

- Avoid negative currency or duplicate purchase callbacks.

- Show max-level state and disable the purchase button when capped.

- Use a versioned save schema so future economy changes can be migrated.

## 8. Biomes and Visual Progression

### 8.1 Biome schedule

| **Biome**        | **Wave band** | **Visual direction**                                     | **MVP assets**                                |
|------------------|---------------|----------------------------------------------------------|-----------------------------------------------|
| Jungle           | 1–3           | Earthy green/brown ground, sparse plants, stones, roots. | Ground palette + 4–6 props + Chaser variants. |
| Pyramid / Desert | 4–6           | Sandstone, muted gold, ruins, small debris.              | Palette + pyramid/stone props.                |
| Graveyard        | 7–9           | Charcoal soil, dead grass, gravestones, fog accents.     | Palette + grave props + darker enemy accents. |

After Wave 9, repeat or rotate existing biomes with increased enemy mix for MVP. New biome content can be added later. The transition should be primarily visual and should not reset the run or remove the player's upgrades

### 8.2 Biome transition behavior

- Trigger after every three completed waves.

- Briefly display biome name and transition animation.

- Swap background palette and decoration set.

- Update eligible enemy variants through wave configuration.

- Keep player position, health, XP, coins, and upgrades intact.

### 8.3 Arena design

Use a broad, open arena with low visual obstruction. The MVP does not need complex map geometry. Small decorative rocks and plants can add texture, but collision-heavy obstacles should be limited because they can trap the player or create pathfinding complexity.

## 9. Screen Inventory and UI Specifications

The following screens cover the MVP's current functionalities. The mockups are concept illustrations; final layout, text, and balance must be implemented and tested in the game engine.

### 9.1 Main Menu

Persistent hub: profile summary, current coin balance, Play, Upgrades, Stats, Settings. The Play button is the primary action. Show best wave and character level if applicable.


*9.1 Main Menu — portrait UI concept*

### 9.2 Gameplay HUD

Top: HP bar, wave and timer, level/XP. Center: player and arena. Bottom-left: virtual joystick. Top-right: pause. Coins/XP pickups should be visible in-world; avoid excessive HUD counters.


*9.2 Gameplay HUD — portrait UI concept*

### 9.3 Level-Up Choice

Pause simulation. Show “Level Up” and exactly three upgrade cards with icon, name, effect, and rarity/stack indicator. One tap selects; no reroll in MVP.


*9.3 Level-Up Choice — portrait UI concept*

### 9.4 Pause Menu

Resume, Restart Run (with confirmation), Settings, Return to Menu (with confirmation). Pause freezes enemies and wave timer. No run rewards are banked until run end.


*9.4 Pause Menu — portrait UI concept*

### 9.5 Wave Complete

Brief summary: wave number, enemies defeated, XP collected, coins collected. Automatically continue after a short transition. Biome change notice appears every third wave.


*9.5 Wave Complete — portrait UI concept*

### 9.6 Game Over / Results

Show waves survived, survival time, enemies killed, coins collected, XP earned, final score, and best-record indicator. Buttons: Home and Play Again.


*9.6 Game Over / Results — portrait UI concept*

### 9.7 Permanent Upgrades

Coin wallet; list of permanent upgrades with current level, next effect, cost, purchase button, and max-level state. Purchases persist immediately.


*9.7 Permanent Upgrades — portrait UI concept*

### 9.8 Player Stats

Best wave, best survival time, total runs, total enemies killed, total coins earned, total upgrades chosen, and best score. All data is local for MVP.


*9.8 Player Stats — portrait UI concept*

### 9.9 Settings

Music, SFX, vibration, damage numbers, language placeholder (English for MVP), privacy policy link. Persist settings locally. Add controls only if implemented.


*9.9 Settings — portrait UI concept*

### 9.10 Navigation map

| **From**           | **Action**      | **To**                              |
|--------------------|-----------------|-------------------------------------|
| Main Menu          | Play            | Gameplay                            |
| Main Menu          | Upgrades        | Permanent Upgrades                  |
| Main Menu          | Stats           | Player Stats                        |
| Main Menu          | Settings        | Settings                            |
| Gameplay           | Pause           | Pause Menu                          |
| Gameplay           | XP threshold    | Level-Up Choice                     |
| Gameplay           | Wave timer ends | Wave Complete / next wave           |
| Gameplay           | HP reaches 0    | Game Over / Results                 |
| Pause Menu         | Resume          | Gameplay                            |
| Pause Menu         | Settings        | Settings overlay or settings screen |
| Results            | Home            | Main Menu                           |
| Results            | Play Again      | New Gameplay run                    |
| Permanent Upgrades | Back            | Main Menu                           |

## 10. Art Direction and Style Guide

### 10.1 Visual north star

Brotato-inspired: compact, chunky, hand-drawn cartoon characters and enemies; strong dark outlines; simple silhouettes; muted earthy arena colors; readable high-contrast pickups; and bold, compact UI panels. The game should feel playful and slightly weird rather than realistic or grim

### 10.2 Style rules

- Use thick dark outlines consistently across characters, enemies, props, pickups, and UI icons.

- Prefer rounded, chunky silhouettes and exaggerated facial features.

- Use simple shading with limited highlights; avoid detailed realistic textures.

- Keep the arena background lower contrast than the player and enemies.

- Use high-saturation colors only for important gameplay elements and feedback.

- Use a consistent outline thickness relative to sprite size.

- Avoid mixing pixel art, photorealism, vector-flat UI, and hand-painted sprites without a deliberate unifying treatment.

### 10.3 Color palette

| **Role**     | **Color direction**       | **Usage**                                  |
|--------------|---------------------------|--------------------------------------------|
| Primary UI   | Charcoal / near-black     | Panels, outlines, HUD containers.          |
| Text         | Warm cream                | Headings and readable primary labels.      |
| Danger       | Muted bright red          | HP bar, damage, critical warnings.         |
| Reward       | Green                     | XP gems and beneficial pickups.            |
| Currency     | Warm gold                 | Coins, purchase cost, score highlights.    |
| Enemy family | Purple / plum             | Common monsters; variants shift hue/value. |
| Terrain      | Muted brown, olive, slate | Biome ground and decoration.               |

### 10.4 Typography

- Use a bold condensed display face for headings and wave labels; use a highly legible sans-serif for body and stats.

- Prefer uppercase for short labels, not paragraphs.

- Use consistent text hierarchy: screen title \> section title \> button label \> supporting text.

- Add dark outline or shadow to floating damage numbers where background contrast varies.

### 10.5 Sprite and animation guidance

| **Asset**   | **Guideline**                                                                                      |
|-------------|----------------------------------------------------------------------------------------------------|
| Player      | Distinct silhouette, warm body tone, recognizable head/weapon shape; always readable amid enemies. |
| Enemies     | Each archetype must differ by silhouette and movement, not color alone.                            |
| Pickups     | Large, simple icon with bright fill and outline; brief glow/pulse is acceptable.                   |
| VFX         | Short, low-cost effects; limit persistent particles and overlapping damage numbers.                |
| Environment | Small scattered props, low contrast, no large detail that competes with combat.                    |

### 10.6 UI component system

- Panels: dark charcoal fill, thick dark border, subtle warm edge.

- Primary button: warm yellow/gold with dark text and strong pressed state.

- Secondary button: dark gray panel with cream label.

- Cards: dark panel, colored icon area, clear upgrade title and effect.

- Bars: red health, green XP; use text/numeric values as well as color.

- Icons: consistent stroke, chunky shapes, simple silhouettes.

### 10.7 Asset production pipeline

7.  Create a style sheet and reference board before producing full asset sets.

8.  Design player, three MVP enemies, pickups, and UI icons as a small cohesive set.

9.  Build assets at a consistent scale and outline thickness.

10. Export transparent sprites and optimized textures.

11. Import into Godot and verify readability at actual phone resolution.

12. Review assets in dense gameplay—not only in isolated previews.

## 11. Audio and Feedback

### 11.1 MVP audio

- One looping biome music track or a small set of loops.

- Player attack sound.

- Enemy hit and death sounds.

- XP pickup sound.

- Coin pickup sound.

- Level-up sound.

- Wave transition cue.

- Player damage and death cues.

- UI click/selection sounds.

### 11.2 Feedback principles

Every important action should have at least one clear feedback channel: animation, sound, UI change, or screen effect. Avoid stacking loud or visually intense effects for every hit. The player should be able to distinguish damage taken, enemy death, XP pickup, coin pickup, and level-up

### 11.3 Vibration

Optional short vibration for damage, level-up, and rare rewards. Provide a setting to disable it. Avoid continuous vibration during normal combat.

## 12. Technical Architecture

### 12.1 Recommended engine

Godot 4 is the recommended starting engine for a 2D, single-player, portrait game. It provides scene-based composition, resource-driven data, Android export, and an iOS export path through Xcode. Unity is a reasonable alternative if the project later depends on a large mobile monetization/SDK ecosystem or advanced 3D requirements

### 12.2 High-level modules

| **Module**          | **Responsibility**                                             |
|---------------------|----------------------------------------------------------------|
| GameFlowManager     | Owns scene transitions and high-level game states.             |
| RunManager          | Run timer, wave number, run wallet, survival stats, run reset. |
| PlayerController    | Movement, health, collision, input.                            |
| WeaponSystem        | Target selection, cooldowns, projectiles, damage.              |
| EnemySpawner        | Wave-based spawn schedule, enemy caps, spawn distance.         |
| EnemyController     | Movement, health, contact damage, death.                       |
| PickupSystem        | XP/coin pickup behavior and collection.                        |
| UpgradeManager      | Candidate generation, card selection, effect application.      |
| StatAggregator      | Combines base, permanent, and run modifiers.                   |
| Profile/SaveManager | Persistent wallet, permanent upgrades, settings, records.      |
| UI screens          | Presentation and user input; should not own core game rules.   |

### 12.3 Suggested project structure

Use scenes for reusable entities and resources for data. Keep the exact folder names flexible, but maintain clear separation between scenes, scripts, resources, assets, tests, and documentation.

res://  
scenes/  
main_menu/  
gameplay/  
entities/  
ui/  
scripts/  
managers/  
player/  
enemies/  
combat/  
pickups/  
upgrades/  
ui/  
resources/  
enemies/  
upgrades/  
waves/  
biomes/  
weapons/  
assets/  
characters/  
enemies/  
environments/  
ui/  
audio/  
tests/  
docs/

### 12.4 Architecture principles

- Keep gameplay logic independent from UI presentation.

- Use signals/events for health changes, XP collection, level-up, wave changes, and run end.

- Use data resources for enemy stats, upgrade effects, wave composition, and biome configuration.

- Use object pooling for frequent projectiles, enemies, and floating damage numbers if profiling shows allocation/instantiation overhead.

- Avoid global mutable state except a small, intentional set of autoload services.

- Make random number generation deterministic within a run when useful for debugging; seed can be recorded in dev builds.

### 12.5 Performance budget

Target stable 60 FPS on a representative mid-range device where feasible. Establish a tested maximum simultaneous enemy count and projectile count. Use profiling to set exact caps; do not choose arbitrary high values before testing. Consider lower particle density and simplified effects on weaker devices

## 13. Save Data and Economy

### 13.1 Local profile fields

| **Field**          | **Type**          | **Notes**                                                 |
|--------------------|-------------------|-----------------------------------------------------------|
| schema_version     | int               | Increment when save format changes.                       |
| coins              | int               | Persistent wallet; must never be negative.                |
| upgrade_levels     | map\<string,int\> | Permanent upgrade levels.                                 |
| best_wave          | int               | Best completed/entered wave; define one consistent rule.  |
| best_time_seconds  | float/int         | Best survival time.                                       |
| best_score         | int               | Best score.                                               |
| total_runs         | int               | Increment when a run starts or ends; choose and document. |
| total_kills        | int               | Lifetime enemies defeated.                                |
| total_coins_earned | int               | Lifetime coins earned.                                    |
| settings           | object            | Music, SFX, vibration, damage numbers.                    |
| unlocks            | array             | Reserved for future character/biome unlocks.              |

### 13.2 Save behavior

- Save profile after run completion and after each successful permanent purchase.

- Save settings when changed or when leaving settings.

- Use a versioned JSON or ConfigFile-based format appropriate to Godot.

- Handle missing/corrupt save files with safe defaults; do not crash on load.

- Do not store secrets or personal information in local save data.

### 13.3 Transaction safety

A purchase must validate wallet and upgrade cap, deduct the price, increment the level, apply the permanent effect on the next run, and save. If purchase processing fails, do not partially update the wallet and level.

## 14. MVP Scope and Feature Priorities

### 14.1 Must-have (MVP)

- Portrait single-player gameplay.

- Virtual joystick and automatic attack.

- One playable character and one weapon.

- Three common enemy archetypes plus one elite variant.

- 45-second wave timer and endless progression.

- Three biomes or three theme sets; transition every 3 waves.

- XP, level-up, three upgrade choices, eight in-run upgrades.

- Coins, run reward banking, five permanent upgrades.

- Main menu, gameplay HUD, level-up, pause, wave transition, results, upgrades, stats, settings.

- Local save, score records, sound, basic VFX.

- Android and iOS builds and device testing.

### 14.2 Should-have if time allows

- A simple healing pickup.

- One weapon variation.

- Biome-specific enemy visual variants.

- Damage number toggle.

- Basic tutorial prompt on first run.

### 14.3 Won't-have in MVP

- Online multiplayer or co-op.

- Cloud saves or accounts.

- Online leaderboards.

- Ads or in-app purchases.

- Multiple playable characters.

- Cosmetic shop and skins.

- Daily quests, battle pass, achievements.

- Weapon evolution trees and reroll/banish systems.

- Boss encounters and elaborate map obstacles.

### 14.4 Scope control rule

A new feature is accepted into MVP only if it is required to complete the core loop, solve a tested usability problem, or meet platform release requirements. Otherwise, add it to the post-MVP backlog.

## 15. Production Roadmap

| **Phase**             | **Deliverable**                                                 | **Exit criterion**                                       |
|-----------------------|-----------------------------------------------------------------|----------------------------------------------------------|
| P0 — Pre-production   | GDD, style guide, input and orientation decision, project repo. | Scope approved; no major unresolved core-loop decisions. |
| P1 — Graybox          | Player movement, enemy chase, arena, health, automatic attack.  | A playable 60–90 second prototype exists.                |
| P2 — Combat loop      | Enemy death, XP/coins, pickups, wave timer.                     | Player can survive, kill, and collect.                   |
| P3 — Level-up         | XP threshold, three choices, upgrade effects.                   | Level-up pauses and resumes correctly.                   |
| P4 — Run flow         | Wave transitions, death, results, restart.                      | Complete run loop works end-to-end.                      |
| P5 — Meta progression | Coin banking, permanent upgrade shop, local save.               | Purchase persists across app restart.                    |
| P6 — Art/UI pass      | Original sprites, UI, biomes, audio.                            | Game is visually coherent and readable.                  |
| P7 — Alpha/beta       | Device testing, tuning, bug fixing.                             | No release-blocking defects; performance targets met.    |
| P8 — Store release    | Store assets, signing, review, staged rollout.                  | Approved and published on both platforms.                |

### 15.1 Suggested first milestone

The first milestone should be a graybox vertical slice—not a finished menu. Within the first development cycle, prove that moving, attacking, enemy pressure, XP, and level-up choices are fun. Replace placeholder art only after the loop is validated

## 16. QA, Performance, and Device Testing

### 16.1 Functional test areas

- Movement: joystick dead zone, edge movement, release behavior, app pause/resume.

- Combat: targeting, cooldown, projectile hit, damage, enemy death, elite reward.

- XP: pickup, threshold, multiple level-ups, choice selection, pause/resume.

- Wave: timer, transition, biome schedule, player death near wave end.

- Economy: coin drop, banking, purchase validation, max level.

- Save: first launch, normal load, corrupt/missing file, app force-close, app restart.

- UI: safe areas, button states, navigation, confirmation dialogs.

### 16.2 Device matrix

| **Test class**        | **Minimum coverage**                                                                |
|-----------------------|-------------------------------------------------------------------------------------|
| Android low/mid-range | At least one physical lower-mid device and one modern device.                       |
| iPhone                | At least one smaller-screen iPhone and one notch/dynamic-island model if available. |
| Screen ratios         | Verify HUD and joystick placement on different portrait aspect ratios.              |
| OS versions           | Test minimum supported OS and a current OS version.                                 |
| Input                 | One-handed movement, joystick edge cases, pause/resume, multitouch if needed.       |

### 16.3 Performance checks

- Frame rate under maximum enemy density.

- Memory growth over a long run.

- Scene transition/loading time.

- Thermal behavior during extended play.

- Battery consumption and unnecessary background activity.

- Projectile/enemy object count and cleanup.

- Texture sizes and mobile rendering settings.

### 16.4 Release-blocking defects

- Crash or freeze during gameplay or save/load.

- Coins or upgrades lost or duplicated.

- Player can become permanently stuck.

- Level-up choice cannot be selected.

- Wave timer or run state becomes inconsistent.

- Critical UI clipped or unusable on supported screen sizes.

- Performance falls below the agreed minimum on target devices.

## 17. Publishing and Release Checklist

### 17.1 Store preparation

- Choose final game title and package/bundle identifiers.

- Create app icon and store screenshots from actual gameplay.

- Write description and support contact.

- Prepare privacy policy and data declarations based on actual SDK/data use.

- Set age/content rating and target audience correctly.

- Configure Android signing and iOS signing/provisioning.

- Verify platform SDK and target API requirements at release time.

### 17.2 Android

- Export signed Android App Bundle (AAB) for Google Play.

- Test a release build—not only a debug APK.

- Use Play Console internal/closed testing tracks.

- Check current testing and production-access requirements for the account.

- Review Play App Signing, permissions, Data safety, and content rating.

### 17.3 iOS

- Export the Godot project to Xcode.

- Build and test on a physical iPhone.

- Configure bundle ID, signing, capabilities, and app icon.

- Upload build to App Store Connect.

- Distribute beta through TestFlight.

- Complete App Privacy details and App Review information.

- Submit for review and release after approval.

### 17.4 Staged launch

Prefer a staged rollout where available. Monitor crash reports, reviews, and support feedback. Keep a known-good build and release notes. Avoid launching major monetization or SDK changes in the same release as core gameplay changes.

## 18. Risks and Mitigations

| **Risk**                        | **Impact**                              | **Mitigation**                                                          |
|---------------------------------|-----------------------------------------|-------------------------------------------------------------------------|
| Scope creep                     | MVP delayed; systems remain unfinished. | Use must/should/won't list and change control.                          |
| Combat visual clutter           | Player cannot read threats.             | Strong silhouettes, restrained VFX, player outline, cap damage numbers. |
| Difficulty spikes               | Early churn and unfair deaths.          | Tune spawn rate separately from HP/damage; playtest wave bands.         |
| Poor mobile performance         | FPS drops, heat, battery drain.         | Enemy/projectile caps, pooling, profiling, scalable effects.            |
| Save/economy bugs               | Progress loss or exploit.               | Atomic purchase logic, schema versioning, save tests.                   |
| Late iOS integration            | Release delay.                          | Export to iOS and run on device early in production.                    |
| AI-generated code inconsistency | Debugging and architecture debt.        | Small prompts, code review, tests, consistent project conventions.      |
| Asset inconsistency             | Game lacks cohesive identity.           | Style guide, palette, outline rule, central asset review.               |

### 18.1 AI-assisted development policy

- Use AI to draft systems, test cases, documentation, and data resources; do not accept unreviewed bulk generation.

- Give the agent the current architecture and acceptance criteria.

- Request one bounded feature at a time.

- Ask for changed files, assumptions, manual test steps, and known risks.

- Run the game and inspect generated scenes/resources before committing.

- Do not let generated code silently introduce unplanned plugins or monetization SDKs.

## 19. Post-MVP Roadmap

| **Priority** | **Feature**                          | **Reason to add**                                        |
|--------------|--------------------------------------|----------------------------------------------------------|
| P1           | More weapons and weapon synergies    | Increase run variety after core balancing.               |
| P1           | One boss or elite wave event         | Create a milestone and test build strength.              |
| P1           | More playable characters             | Give players different starting strategies.              |
| P2           | Additional biomes and enemy families | Expand content and visual progression.                   |
| P2           | Achievements and unlocks             | Add long-term goals.                                     |
| P2           | Cloud save                           | Support cross-device progression.                        |
| P3           | Leaderboards                         | Add score competition once score integrity is designed.  |
| P3           | Rewarded ads / IAP                   | Monetization after retention and gameplay are validated. |
| P3           | Daily missions / events              | Support ongoing engagement.                              |

Monetization should be added only after the game has a stable, enjoyable core loop. Rewarded ads are generally less disruptive than forced ads, but platform billing, consent, privacy, and SDK requirements must be reviewed before implementation

## 20. MVP Acceptance Criteria

- [ ] Player can launch the app and reach the main menu.

- [ ] Player can start a run and move using a portrait virtual joystick.

- [ ] Primary weapon automatically targets and attacks valid enemies.

- [ ] Enemies spawn continuously and use at least three distinct archetypes.

- [ ] Enemy death produces XP and can produce coins.

- [ ] XP collection triggers a level-up at the configured threshold.

- [ ] Level-up pauses gameplay and presents three valid upgrade choices.

- [ ] Selected upgrades affect the correct run stats and reset after death.

- [ ] Each active wave lasts 45 seconds; pauses and level-up choices do not consume active wave time.

- [ ] Biome theme changes after every three completed waves without resetting run progression.

- [ ] Difficulty increases in a controlled, data-driven manner.

- [ ] Player death ends the run and displays results.

- [ ] Run coins are banked and persist after app restart.

- [ ] Permanent upgrades can be purchased with validation and persist.

- [ ] Best wave, best time, best score, and lifetime stats are saved locally.

- [ ] All MVP screens have functional navigation and no dead buttons.

- [ ] Settings changes persist and affect their respective systems.

- [ ] Game runs on physical Android and iOS devices in portrait mode.

- [ ] Performance remains within the agreed device-tested budget during a dense wave.

- [ ] No release-blocking crash, save corruption, or progression loss remains.

## Appendix A — Decisions Locked for MVP

| **Decision**           | **MVP baseline**                                                                                     |
|------------------------|------------------------------------------------------------------------------------------------------|
| Orientation            | Portrait                                                                                             |
| Mode                   | Single-player, offline-first                                                                         |
| Core attack            | Automatic targeting/attack                                                                           |
| Movement               | Virtual joystick                                                                                     |
| Wave duration          | 45 seconds active time                                                                               |
| Biome cadence          | Every 3 completed waves                                                                              |
| Level-up               | Choose 1 of 3 randomized upgrades                                                                    |
| Run currency           | Coins banked on run end                                                                              |
| Persistent progression | Permanent stat upgrades                                                                              |
| Content baseline       | 1 hero, 1 weapon, 3 common enemy types + elite, 3 biome themes                                       |
| Engine                 | Godot 4 recommended; engine choice should be finalized before implementation                         |
| Visual direction       | Original art using chunky, thick-outline, hand-drawn cartoon style inspired by Brotato's readability |

## Appendix B — Open decisions before production

- Final game title and logo.

- Final hero design and original enemy designs.

- Exact minimum Android/iOS versions and device performance target.

- Final base stats and numerical balance values.

- Whether healing pickup is included in MVP.

- Whether wave transition is automatic or offers an optional continue prompt after playtesting.

- Final save implementation and backup strategy.

- Final store account and release schedule.

## Appendix C — Reference note

The generated concept sheet and screen mockups in this document are visual direction only. They contain illustrative placeholder labels, values, and art. Final production assets should be original and final UI text should be implemented as editable game UI, not embedded in artwork.

GDD REVISION ADDENDUM — v2.0

This addendum supersedes conflicting v1 screen, wave-reward, currency, and production-tooling details. All other v1 gameplay and MVP requirements remain in force unless explicitly changed here.

## Revision Summary

- Portrait-only mobile layout (9:16 design canvas; adaptive safe areas for notches and system bars).

- Main menu becomes a survivor/equipment hub inspired by the reference layout, redrawn in the original Scrap Survivor / Brotato-inspired visual language.

- Wave-completion reward is granted while gameplay continues; no wave-complete full-screen pause.

- Diamonds are a second persistent currency. Run diamonds are banked only through the end-of-run settlement.

- Pause control is at the upper-left beside the health display; virtual joystick is bottom-center.

- Pause remains visible and tappable on level-up choice UI.

- Pause menu contains a concise run-stat summary; detailed stats live on the separate Player Stats screen.

- Every completed wave produces a reward/drop; biome changes every three waves, with three visual variants per biome.

## 21. UI Layout and Screen Specifications — v2.0

### 21.1 Global UI rules

- Use a 9:16 portrait reference canvas (e.g. 1080×1920) and scale by anchors/containers, not fixed pixel positions. Respect safe areas on iPhone and Android.

- Keep text, currency icons, and actionable controls inside safe margins. Touch targets should be at least 44×44 points on iOS and approximately 48×48 dp on Android where practical.

- Use dark charcoal outlines, warm orange/cream arena colors, yellow rarity/action accents, red danger/health accents, and purple high-rarity accents. The reference informs hierarchy and density, not copied artwork or exact UI assets.

- Use a consistent panel grammar: dark outer stroke (3–5 px at reference resolution), warm inner fill, slight offset shadow, compact uppercase labels, and rarity color strip/frame.

- Use a single icon family with strong silhouettes. All gameplay text must remain readable over moving combat; use dark text on light panels or white text with dark stroke.

- UI transitions: short scale/fade (100–180 ms) for toasts and panels; avoid blocking animation during combat unless the player explicitly opens a modal.

### 21.2 Main Menu — Survivor & Equipment Hub

The main menu is a persistent camp/hub. It should expose the player's build and progression at a glance, using the attached equipment screen as a layout reference while retaining the game's original mascot, icons, palette, and typography.

- Top bar: profile portrait/character name and level; energy/stamina only if an energy system is actually implemented; banked coins and banked diamonds. Do not include an unused energy timer in MVP.

- Primary stat strip: ATK, Max HP, Defense, and optionally Move Speed. Show derived values after equipment and permanent upgrades are aggregated.

- Center stage: large survivor/character preview with a small idle animation and camp/biome-themed backdrop.

- Equipment slots around character: weapon, head, body, hands/gadget, boots, and accessory. MVP may expose fewer slots; keep slot geometry extensible. Tap a slot to inspect/replace equipment.

- Below character: prominent PLAY button. Secondary tabs: Upgrades, Inventory/Equipment, Stats, Shop, Settings. Keep navigation labels/iconography consistent across screens.

- Inventory: scrollable grid of equipment cards. Cards show rarity border, item icon, level, rank, equipped marker, and upgrade/merge affordance only if that mechanic is included in MVP.

- Do not place every inventory item on the first menu viewport. The main screen prioritizes character, core stats, currencies, and PLAY; inventory opens as a dedicated panel/screen.


Figure 21-1. Main menu / equipment hub layout concept.

### 21.3 Gameplay HUD

- Upper-left: health bar and current/max HP. Place the pause button immediately beside the health bar, also in the upper-left cluster. It must remain visible above gameplay and never be hidden by a level-up overlay.

- Upper-center: wave number and remaining time. Use a compact timer; do not use a large blocking banner for ordinary wave completion.

- Upper-right: in-run coin and diamond counts. Keep numbers compact and avoid multiple unrelated currencies in the MVP HUD.

- Center field: player, enemies, drops, and biome props. Keep enemy silhouettes and pickup glows distinct from ground clutter.

- Bottom-center: virtual joystick anchored to the bottom-center safe area. Its thumb region must not overlap the player's position or important loot UI; tune the dead zone and max radius for one-thumb play.

- Optional auto-attack is the recommended MVP combat control. The player moves to aim/position while weapons attack automatically; avoid adding a second right-side attack joystick unless manual aiming becomes a tested design requirement.

- Pause button must be a separate input target and should not be covered by damage numbers, level-up cards, or reward toasts.


Figure 21-2. Gameplay HUD with upper-left pause/health and bottom-center joystick.

### 21.4 Level-Up Choice Screen

- Present three upgrade cards with icon, name, rarity, concise effect, and optional current→new value.

- Dim the arena moderately and pause the simulation while the player chooses (this is a deliberate choice pause, not a wave-complete pause).

- Keep the pause button visible and interactive at the upper-left. If tapped, the level-up panel is suspended and the pause panel opens; on Resume, return to the same choices without rerolling.

- Once selected, apply the upgrade atomically, close the choice panel, and resume the run. Never reroll choices on app focus loss or pause/resume.


Figure 21-3. Level-up choice screen with persistent pause control.

### 21.5 Pause Menu and Run Summary

Pause is an overlay, not a scene transition that resets combat state. It freezes gameplay simulation and provides Resume, Restart Run (confirmation), and Return to Camp (confirmation).

Display a compact stat summary in two columns or labeled rows:

- Current wave and elapsed time

- EXP level and XP progress

- Coins collected this run

- Diamonds collected this run (not yet banked)

- Current ATK, Defense, HP/Max HP, attack speed, move speed, pickup radius where relevant

- Count of upgrades selected and a compact list of upgrade names (show first 3; tap More for full list)

Do not show all combat telemetry, every damage modifier, and the full upgrade tree in the pause overlay. The separate Player Stats screen is the detailed view.


Figure 21-4. Pause menu with compact run summary.

### 21.6 Wave Complete Reward Toast

- At wave timer completion, resolve the wave, grant the wave-clear reward and create the loot event. Do not pause the game or show a full-screen interstitial.

- Show a compact toast/banner near the upper-middle for approximately 1.5–2.0 seconds: WAVE CLEAR, coin reward, diamond reward (if any), and item/upgrade drop icon.

- Wave reward can be automatically added to the run wallet for MVP; item drops can use a short glowing pickup that the player collects by proximity. Avoid forced reward-choice UI during active combat.

- Begin the next wave after a short configurable transition (recommended 1.0–2.0 seconds), while enemies and movement continue. The toast must not obscure the player or pause control.

- Use a separate rare-item pickup toast for monster drops. The wave-clear reward and random enemy drop are different events and should have distinct visual labels.


Figure 21-5. Three visual variants per biome and non-blocking wave reward toast.

### 21.7 Biome and Wave Art Variation

The biome changes after every three completed waves. Within a biome, rotate among three arena variants every wave (A/B/C) so that the player does not see the same layout for all three waves.

- Biome identity persists for waves 1–3, 4–6, 7–9, etc.; variant changes each wave. Example: waves 1/2/3 use Jungle A/B/C; waves 4/5/6 use Pyramid A/B/C.

- Variants may change prop placement, ground marks, lighting tint, background silhouettes, spawn-edge distribution, and decorative set dressing. Do not change collision/spawn fairness solely for visual variation.

- Use a deterministic variant seed per run/wave for reproducible bug reports and testing.

- Biome transitions use a short non-blocking wipe/fade and biome title toast. Avoid a long cutscene in MVP.

### 21.8 Permanent Upgrades, Player Stats, Settings

Permanent Upgrades: show banked currencies at top; list upgrade rows/cards with icon, current rank, next effect, cost, and purchase button. Display affordability clearly. Purchases must be atomic and saved immediately.

Player Stats: show lifetime and current profile stats in grouped sections: Combat (ATK, HP, Defense, attack speed, crit if implemented), Run Records (best wave, best score, total runs, total kills), Economy (banked coins/diamonds, lifetime earned/spent), and Build (equipped items and permanent upgrade ranks).

Settings: include master/music/SFX volume, vibration toggle, left-handed joystick option, joystick size/sensitivity, damage-number toggle, screen shake toggle, language (only if localization is supported), privacy/legal links, credits, and reset-save option with explicit confirmation. Do not include cloud account, login, or ads settings unless those systems exist.


Figure 21-6. Permanent upgrade screen concept.

### 21.9 Game Over / Results

- Show run score, wave reached, survival time, kills, coins collected, and total diamonds collected during the run.

- Show final ATK and Defense (plus HP/Max HP if useful) and the number of upgrades chosen.

- Provide a compact selected-upgrades summary: item/upgrade icon and name; first 4–6 entries visible, with a scrollable details list.

- Primary action: BANK REWARDS / RETURN TO CAMP. On confirmation, add run coins and diamonds to permanent balances in one save transaction; then return to camp.

- Secondary action: Run Again. Must settle/bank the previous run before starting a fresh run.

- Prevent duplicate reward settlement by assigning each run a unique run_id and storing a settled flag/transaction marker.


Figure 21-7. Game-over results and run reward settlement.

## 22. Currency and Loot Economy — v2.0

### 22.1 Currency definitions

| Currency        | Persistence                             | MVP uses                                                 |
|-----------------|-----------------------------------------|----------------------------------------------------------|
| Coins           | Run wallet → banked at settlement       | Permanent stat upgrades; low-cost shop items if included |
| Diamonds        | Run wallet → banked at settlement       | Equipment boxes/crates and selected special powerups     |
| Equipment drops | Owned inventory after pickup/settlement | Character build; rarity/level/rank shown on card         |

### 22.2 Diamond rules

- Diamonds are a premium-style earnable currency but are not real-money currency in the MVP. No purchase flow or server-backed IAP is required for first release.

- Diamonds may drop from enemies at a low probability, appear in wave-clear rewards, and be awarded from milestone achievements. Use separate balancing tables for coins and diamonds.

- During a run, show diamonds in the temporary run wallet. On death/game over, bank all unspent run diamonds together with coins. If the player force-quits, resume the saved run or recover its unbanked wallet; do not silently erase or duplicate rewards.

- Use diamonds for equipment boxes (random equipment with disclosed rarity probabilities) and a limited set of powerups. Clearly show box contents/rates and avoid paid loot boxes in the MVP.

- Duplicate equipment: MVP recommendation is convert duplicate items into a clearly named salvage material or merge only if the merge system is implemented and explained. Do not silently discard duplicates.

- Never award diamonds twice on repeated result-screen entry, restart, app backgrounding, or save reload.

### 22.3 Wave-clear reward

Each completed 45-second wave grants a guaranteed baseline reward plus a small chance for a bonus item. Suggested tuning starting point (to playtest, not a final balance): 8–15 coins per wave; 0–1 diamonds on selected waves or milestone waves; item chance around 10–20%. Tune for run length and expected shop affordability. The reward is delivered during live gameplay with a non-blocking toast.

Recommended wave state sequence: RUNNING → WAVE_REWARD_RESOLVE → NEXT_WAVE_START → RUNNING. The reward resolve state must not pause player/enemy simulation; only timer/spawn pacing may be adjusted.

## 23. Open-Source-First Toolchain and MCP

Use the following stack as the default. Open-source status, project health, licenses, and MCP compatibility must be checked at adoption time; community MCP servers are not official engine integrations and should be pinned to a reviewed version.

| Stage                 | Recommended tool                                                    | Role                                                     | MCP / integration note                                                                                                           |
|-----------------------|---------------------------------------------------------------------|----------------------------------------------------------|----------------------------------------------------------------------------------------------------------------------------------|
| Game engine           | Godot 4.x Stable + GDScript                                         | 2D mobile game; scenes, UI, gameplay, export             | Godot MCP community servers can run/check scenes, inspect nodes, capture screenshots; select one maintained repo and pin version |
| Code editor           | VSCodium or VS Code                                                 | AI-assisted code editing, terminal, Git                  | MCP configured in coding agent; VS Code itself is not the game runtime                                                           |
| Version control       | Git + Git LFS; GitHub or self-hosted Forgejo                        | Branching, review, large art/audio assets                | Official GitHub MCP server for repo/issues/PR; Forgejo/Git integration may be via API/CLI                                        |
| 2D art                | Krita                                                               | Painted sprites and animation                            | Krita/Inkscape MCP availability is community-dependent; prefer CLI/export scripts and documented asset specs                     |
| 3D/2.5D asset support | Blender                                                             | Model/render props, turntables, sprite renders if needed | Blender MCP community bridge exists; restrict to a project workspace and review outputs                                          |
| Audio                 | Audacity + LMMS + jsfxr/jfxr                                        | Edit SFX, compose music, generate simple effects         | MCP optional; use batch/CLI workflows where stable                                                                               |
| UI planning           | Figma (project file)                                                | Screen flows, components, layout prototypes              | MCP connectors may be third-party; keep canonical UI specs in the GDD and exported PNG/SVG                                       |
| Testing               | GdUnit4 or GUT (verify current Godot compatibility), Godot headless | Unit/integration tests, deterministic gameplay checks    | Godot MCP can run project and inspect errors; CI runs tests independently                                                        |
| Build/CI              | GitHub Actions or self-hosted Forgejo Actions                       | Lint/test/export build artifacts                         | Keep signing credentials in secret storage; never commit keystores/profiles                                                      |
| Android               | Android SDK/ADB + Google Play Console                               | Device testing, signed AAB and store release             | Godot export presets; Play Console is proprietary distribution service                                                           |
| iOS                   | Xcode on macOS + TestFlight + App Store Connect                     | iOS export/signing, device testing, release              | Godot exports an Xcode project; Xcode/macOS is required for iOS release build                                                    |

### 23.1 MCP safety and reliability rules

- Use MCP to inspect, generate, run, and test; do not allow an agent to blindly overwrite the entire project or change project settings without review.

- Pin MCP server version/commit and engine version. Record them in README/toolchain.md.

- Give the agent access only to the project folder. Do not expose signing keys, store credentials, personal files, or production account tokens.

- Require code review for gameplay/economy/save changes. Ask the agent to summarize changed files, tests run, and known risks.

- Keep source assets editable and licensed. Record asset author, source URL, license, and attribution requirements in an asset ledger.

- Treat generated code as a draft. The game must compile, pass tests, and be manually playtested before merge.

## 24. AI-Assisted Development Workflow

**1. Product definition —** Lock the MVP scope, core loop, wave cadence, controls, currencies, screen flow, and acceptance criteria. Create a short feature brief for each milestone.

**2. UX and screen design —** Create portrait wireframes in the project Figma file. Define safe areas, component sizes, hierarchy, and screen transitions. Review on a real phone-sized viewport

**3. Art direction + asset inventory —** Create a character/enemy/biome/UI asset list, sprite sheet conventions, animation states, palette, outline width, and licensing ledger. Produce a small vertical-slice art set before expanding

**4. Project foundation —** Create Godot project, folder conventions, input actions, autoloads, save schema, scene navigation, Git repository, and CI. Commit a clean baseline

**5. Vertical slice first —** Implement one character, one weapon, 2–3 enemies, one arena, one 45-second wave, one XP level-up, one wave reward, death, and result settlement. Validate feel before content production

**6. AI code generation loop —** Write a scoped task with expected files, constraints, acceptance criteria, and tests. Agent inspects existing project → proposes plan → changes a small batch → runs Godot checks/tests → captures screenshot → reports diff. Human reviews and commits

**7. Data-driven content —** Represent enemies, weapons, upgrades, drops, biome variants, and permanent upgrades as Resource/JSON data rather than hardcoded branches. Validate schema and balance values

**8. UI integration —** Implement reusable panels/cards/buttons/toasts and use a shared theme. Test scaling, notches, touch targets, readability, and modal input behavior

**9. Testing —** Automate deterministic unit tests (damage, XP, wave transitions, reward math, save transactions); run headless CI; use MCP or test harness to launch scenes and capture screenshots; test on physical Android and iPhone

**10. Performance + polish —** Profile enemy counts, draw calls, particles, pooling, texture sizes, battery/thermal behavior, and 60/30 FPS targets on low/mid-tier devices. Add sound, haptics, hit feedback, and accessibility settings

**11. Release candidate —** Freeze feature scope; bump version/build; create signed Android AAB and iOS archive; test fresh install, upgrade install, offline behavior, app pause/resume, save migration, and crash recovery

**12. Store release —** Prepare store listing, screenshots, icon, age rating, privacy disclosures, support URL, review notes, and release tracks. Start with closed testing/TestFlight, then staged rollout; monitor crashes and feedback

### 24.1 AI task prompt template

> Task:  
> Context / current architecture:  
> Files allowed to change:  
> Acceptance criteria:  
> Non-goals:  
> Constraints (Godot version, GDScript style, mobile performance, save compatibility):  
> Tests to add/run:  
> Required verification (scene launch, screenshot, logs):  
> Report format (files changed, behavior, tests, risks, follow-up):

## 25. Testing and Release Gates — revised

- Gameplay: wave timer reaches exactly 45 seconds; wave clear rewards once; biome variant rotates every wave; biome changes every third completed wave; no duplicate reward on pause/resume or app restart.

- HUD: pause control remains tappable during level-up; pause control never overlaps health, notch, reward toast, or damage effects; joystick stays bottom-center across aspect ratios.

- Economy: coin/diamond run wallets settle exactly once; diamonds persist after death; equipment box probabilities are transparent; insufficient currency blocks purchase without mutation.

- Save integrity: crash/force-close before and after settlement; corrupt save fallback; schema migration; duplicate settlement prevention; save file atomic write/backup.

- UI: text readability at smallest supported screen, safe areas, left-handed option, touch targets, reduced motion/screen shake, vibration toggle.

- Performance: target stable 60 FPS on target mid-tier device; define acceptable low-end fallback (e.g. 30 FPS) after profiling; cap active enemies/particles and pool reusable nodes.

- Store compliance: current target SDK and store policies checked immediately before release; privacy disclosures match actual SDK/data collection; app is complete and reviewable.

## 26. Store Deployment Checklist

### 26.1 Android / Google Play

- Export a signed Android App Bundle (.aab), not only a local APK. Keep upload key and passwords out of Git and CI logs.

- Use internal testing first, then closed testing if required for the developer account, then production staged rollout.

- Complete app name, short/full description, icon, feature graphic, portrait screenshots, content rating, target audience, data safety form, privacy policy URL, app access/reviewer instructions, and ads declaration.

- Check current target API policy before every submission. Google Play's published policy states new apps and updates must target Android 16 / API 36 or higher from August 31, 2026; verify whether the policy changes before release.

### 26.2 iOS / App Store

- iOS release export requires macOS and Xcode. Godot exports an Xcode project; configure Bundle ID, Team ID, signing, capabilities, icons, and privacy manifests as applicable.

- Test device builds and distribute beta through TestFlight. Upload the archive/build to App Store Connect and submit the version for App Review.

- Complete app metadata, age rating, privacy nutrition labels, screenshots, support/privacy URLs, review notes, and account/demo access if applicable.

- Apple Developer Program membership is currently listed at US\$99/year (local pricing may vary). App Store review and policies must be checked before each release.

### 26.3 Store account fees (planning estimate)

Google Play full distribution account: currently listed as US\$25 one-time. Apple Developer Program: currently listed as US\$99 per year. Fees, regional pricing, account verification, and testing requirements can change; verify directly in each console before budgeting.

## 27. Updated MVP Priority

| Priority | Feature                                                                                                        |
|----------|----------------------------------------------------------------------------------------------------------------|
| P0       | Main menu hub; character preview; equipment slots/inventory; ATK/HP/Defense display; play button               |
| P0       | Portrait gameplay HUD; bottom-center joystick; upper-left health + pause; auto-attack                          |
| P0       | 45-second waves; three biome variants; biome change every three waves                                          |
| P0       | XP level-up with three choices; pause remains visible/usable on choice screen                                  |
| P0       | Wave-clear reward toast during active gameplay; no full-screen wave pause                                      |
| P0       | Coins + diamonds; run wallet and safe settlement/banking after run                                             |
| P0       | Pause panel with compact run stats; restart/resume/return confirmation                                         |
| P0       | Game-over summary including diamonds, final ATK/Defense, chosen upgrades                                       |
| P0       | Permanent upgrades, player stats, settings                                                                     |
| P1       | Equipment boxes, duplicate salvage/merge, expanded rarity, advanced inventory filters                          |
| P1       | Cloud save, analytics, achievements, ads/IAP, social features — only after retention and economy are validated |

## 28. Reference and Current Platform Notes

The attached Survivor.io equipment screen is a layout reference for equipment visibility, character-centered presentation, stat hierarchy, and inventory density. The game must use original characters, icons, typography, item art, UI compositions, and names; do not copy proprietary assets.

Current platform notes checked for this revision (verify again at release):

- Godot documentation confirms iOS export requires macOS and Xcode and produces an Xcode project for signing/building.

- Google Play policy page currently specifies API 36 for new apps and updates from August 31, 2026.

- Apple Developer Program enrollment currently lists US\$99 annual membership; Google Play full distribution currently lists US\$25 one-time registration.

Useful official / project references:

- https://docs.godotengine.org/en/stable/tutorials/export/exporting_for_android.html

- https://docs.godotengine.org/en/latest/tutorials/export/exporting_for_ios.html

- https://support.google.com/googleplay/android-developer/answer/11926878

- https://support.google.com/googleplay/android-developer/answer/6112435

- https://developer.apple.com/programs/

- https://developer.apple.com/app-store/review/guidelines/

- https://github.com/OREBRON/godot-mcp

- https://github.com/github/github-mcp-server

- https://github.com/ricky-yosh/blender-mcp

## Appendix D — Provided UI Reference

The user-provided Survivor.io screenshot was used to inform the main-menu information architecture. It is included as a reference only; it is not an approved final asset.

