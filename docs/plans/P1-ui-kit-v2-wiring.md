# Plan P1-ui-kit-v2-wiring: put UI kit v2 into the game

Status: **Approved by developer** (2026-12-19)
Source: `docs/ui_kit/ui_v2_handoff.md` (approved screens, tokens, export names, 9-slice margins).

## Goal
Every screen looks like its approved Figma frame on V2 / Screens, using the v2 art, with no
change to game rules, save data or strings that already exist.

## What exists
- `UiKit` builds one Theme from `UiKitConfig` (`resources/ui/ui_kit.tres`); every screen sets
  `theme = UiKit.theme()`. v1 frames live in `assets/ui/` (A-033).
- Screens are built in code: `hub.gd` (camp, shop, equipment, settings tabs), `hud.gd`,
  `level_up_overlay.gd`, `pause_overlay.gd`, `results.gd`, `tutorial_overlay.gd`,
  `toast_view.gd`, `wave_banner.gd`, `touch_joystick.gd`. Their models hold no layout and do
  not change.

## Approach
Swap the look at the `UiKit` / `UiKitConfig` layer first, so most screens change with no
per-screen code; then fix each screen's layout to its frame.

## Steps (one PR each, small commits)
1. **Export the art.** Script `tools/art/ui_v2_export.py`: cut sources → 50 % → `assets/ui/v2/`
   with the handoff names (`ui_btn_primary_default.png` …), linear filter. Ledger row A-041.
   No `_ph` suffix (approved art).
2. **Config v2.** Add the new textures and margins to `UiKitConfig` (tab, chip, toggle track,
   knob, joystick base, toast, badge, parchment label, socket, divider, wide card, stone panel,
   primary/secondary button sets) as a new `resources/ui/ui_kit_v2.tres`; numbers from the
   handoff §4 go into `balance_data.md` "UI kit" first. `UiKit.CONFIG_PATH` points at v2.
   Stretch: `AXIS_STRETCH_MODE_TILE_FIT` on rails with chips (inspector note).
   Primary buttons use their own lantern-rim art, so `primary_tint` is dropped.
   Text: Cinzel Bold (titles) and Noto Sans (body) — the font files need your OK (the
   download was set aside earlier); until then the current fonts stay.
3. **HUD and joystick.** Bars with the v2 frame and inset; coin/timer/kill chips; pause knob;
   boss bar full width with the banner hidden; low-HP edge glow; toast with the parchment tag;
   joystick base + knob. Check against HUD Forest/Desert/Ruined.
4. **Level up.** Three stacked wide cards (icon socket left, name, description, rarity rim),
   selected glow and chevron, TAKE IT. Replaces the tall cards on screen; the tall card frame
   stays in the kit.
5. **Camp.** Top chips, settings knob, hero with lantern light, best-run label, PLAY primary,
   Equipment and Upgrades secondary with the badge. Shop, equipment and settings stop being
   tabs on the camp and open as their own screens with a close knob (as in Figma).
6. **Shop, inventory, settings.** Shop rows on the wide card (can buy / not enough coins /
   maxed + check); inventory slots around the hero, 8-slot bag page, detail card with EQUIP;
   settings sections with dividers, sliders, Left/Right and text-size tabs (96 px hit area),
   reduced-motion toggle.
7. **Pause, results, tutorial.** Pause panel with stats and upgrades taken; SURVIVED / FALLEN
   with the parchment label, NEW badge on the record row, reward chips; tutorial parchment,
   drag hint from the knob, step dots, Skip.

## Strings
Reuse existing keys. New text (e.g. "Upgrades taken", "This run", "Not enough coins",
"Maxed", "Fills an empty slot", "Bag") gets new keys in `localization/strings.csv`; I list
them in each PR.

## Tests
- Existing model tests stay green (no rule changes).
- New: each screen scene loads with zero errors; every button ≥ 96 px hit area; every label
  fits its box at text scale 100 / 115 / 130 %; `UiKit.theme()` has no missing texture.
- Screenshots per screen at 1080 × 1920 next to the Figma frame; Android emulator run at the
  end (D-063).

## Not in this plan
Equipment icons and real item names, a campsite illustration, the SURVIVED gold question,
Frozen Tundra. These stay open items in the handoff.

## Risks
- Camp tabs becoming separate screens changes navigation; back button must close them.
- Fixed Figma layouts vs. real phone sizes: use anchors and the safe-area node, not absolute
  positions.
- Font files: need approval before adding.

## Questions for the developer
1. OK to turn camp tabs into separate screens (step 5)?
2. OK to add the Cinzel and Noto Sans font files (both OFL)?
