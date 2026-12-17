# Acceptance Checklists

Tick only when verified **on a physical device** unless marked (CI). Release blockers are at the bottom.
Source: GDD §20 (MVP criteria) and §25 (revised gates), plus D-entries.

## A. MVP criteria (GDD §20) — target phase in brackets

- [ ] Launch → hub/main menu [P4]
- [ ] Start a run and move with the portrait virtual joystick [P3]
- [ ] Weapon auto-targets and attacks valid enemies [P3]
- [ ] Enemies spawn continuously; ≥3 archetypes + Elite [P3]
- [ ] Elite knight telegraphs its spear lunge before it moves (D-078) [P5]
- [ ] A Boss appears at the last wave of each biome; its attacks are telegraphed; the wave ends when it dies (D-079) [P5]
- [ ] Enemy death gives XP and can give coins [P3]
- [ ] XP triggers level-up at the configured threshold [P3]
- [ ] Level-up pauses and shows 3 valid choices [P3]
- [ ] Upgrades affect the correct stats and reset after the run [P3] (CI)
- [ ] Each wave lasts 45 active s; pause/level-up don't consume time [P3] (CI)
- [ ] Biome changes every 3 completed waves without resetting progression [P4] (CI)
- [ ] Difficulty increases in a data-driven way [P3]
- [ ] Death ends the run and shows results [P4]
- [ ] Coins (and diamonds and items) banked and persist after app restart [P4] (CI)
- [ ] Permanent upgrades purchasable with validation; persist [P4] (CI)
- [ ] Best wave/time/score and lifetime stats saved [P4] (CI)
- [ ] Equipment: drop, collect, bank, equip, hub stats update, persist [P4] (CI)
- [ ] All screens navigable, no dead buttons [P6]
- [ ] Settings persist and take effect [P6]
- [ ] Runs on physical Android and iOS in portrait [P2 blank, P6 full]
- [ ] Performance budget met in a dense wave [P7]
- [ ] No release-blocking crash, save corruption or progression loss [P8]

## B. Gameplay gates (§25)

- [ ] Wave timer reaches exactly 45.0 s of active time (CI)
- [ ] Wave-clear reward granted exactly once, including across pause/resume and app restart (CI)
- [ ] Biome variant rotates A→B→C every wave; biome changes every 3rd (CI)
- [ ] Same seed → same spawns, drops and choices (CI)

## C. HUD & UI

- [ ] Pause tappable during level-up; returns to the same choices
- [ ] Pause never overlaps HP, notch, toast or damage effects
- [ ] Joystick bottom-center on 16:9, 19.5:9, 20:9 and Dynamic Island; left-handed option works
- [ ] Touch targets ≥ 44 pt / 48 dp; body text ≥ ~28 px at 1080 wide
- [x] Rarity and state are shown by shape + label, not colour alone (7.4, emulator)
- [x] Reduced shake/flash, damage-number toggle and vibration toggle work (7.3/7.4, tests + emulator; vibration itself needs a phone)

## D. Economy & save

- [ ] Run wallets settle exactly once (death, Return to Camp, Restart, Run Again) (CI)
- [ ] Insufficient currency blocks purchase with **no mutation** (CI)
- [ ] Force-close before and after settlement → no loss, no duplication (manual + CI)
- [ ] Corrupt `profile.json` → `.bak` → defaults, with no crash (CI)
- [ ] Schema migration from every previous fixture (CI)
- [ ] Atomic write: tmp → rename, `.bak` kept (CI)

## E. Performance (§9.2 budget)

- [ ] 60 FPS mid-range (frame time < 16.6 ms with 2–3 ms headroom) at 150 enemies
- [ ] 30 FPS mode stable on low-end
- [ ] Draw calls < ~150; memory < ~400 MB and flat over 20 min
- [ ] Cold start < ~5 s to hub; AAB < ~150 MB; 20-min session without throttling

## F. Store compliance (re-verify at RC)

- [ ] Android target SDK 36; 16 KB page support verified
- [ ] iOS built with Xcode 26+ SDK
- [ ] Privacy answers match behaviour (no data collected); no ads, no IAP
- [ ] No placeholder/debug content; screenshots from real gameplay; no other brands

## Release blockers (any one stops release)

Crash/freeze · save corruption · currency/upgrades/items lost or duplicated · stuck player · unselectable level-up · broken wave timer · clipped critical UI · below performance budget.
