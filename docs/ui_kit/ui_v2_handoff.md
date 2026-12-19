# UI kit v2 handoff

Plan: `docs/plans/P1-ui-kit-v2.md` (gate 5). Approved by the developer on 2026-12-19.
Figma file `HQE9LqTSW5MWAe69Km0LXK`, pages **V2 / Direction**, **V2 / Components**, **V2 / Screens**, **V2 / Handoff**.
Art sources: `art_src/ui_v2/` (prompts, raw Codex output, magenta-keyed cuts). Ledger rows A-038, A-039, A-040.

Nothing in the game uses v2 yet. Wiring is a separate code task (see the last section).

## 1. Screens (1080 × 1920)

| Frame | Figma id | Notes |
|---|---|---|
| HUD — Forest | 68:15 | Normal state: HP, XP, coins, timer, kills, pause, wave banner, toast, joystick |
| HUD — Desert | 68:45 | Low HP (28 / 200), red edge glow, rare toast |
| HUD — Ruined | 68:77 | Boss fight: full-width boss bar under the coin row, banner hidden |
| Camp | 70:57 | Coins, diamonds, settings, hero with lantern light, best run, PLAY, Equipment, Upgrades (badge) |
| Level up | 70:97 | Three stacked wide cards, selected card glows with a chevron, TAKE IT |
| Pause | 73:90 | Run stats, upgrades taken, Resume / Settings / Leave run (red) |
| Results — Win | 73:132 | SURVIVED, NEW badge on the record row, rewards, Back to camp / Play again |
| Results — Lose | 73:171 | FALLEN, best run, rewards, Try again / Back to camp |
| Shop | 74:132 | Permanent upgrades: can buy, not enough coins, maxed |
| Inventory | 74:203 | Equipped slots around the hero, bag, item detail with Equip |
| Settings | 75:200 | Music, sound, joystick side and size, text size, reduced motion |
| Tutorial — Move | 75:265 | Step 1 of 3, drag hint from the joystick, Skip |

Safe area: keep interactive items 96 px from the top and 48 px from the bottom on notched phones.

## 2. Tokens

Colours (art bible §3/§7; one meaning each):

| Token | HEX | Use |
|---|---|---|
| ink | #171719 | outlines, scrims (70–85 %), text outline |
| charcoal | #303034 | iron |
| slate | #55565B | stone, idle borders |
| stone | #85868A | disabled text, muted labels |
| ash | #B6B5B1 | secondary text, Common |
| bone | #E5E1D7 | headings, selected underline |
| bone_bright | #F5F0E5 | primary text |
| lantern | #E67A2E | primary-action rim only |
| hp | #D94343 | HP, danger, Leave run, not enough coins |
| boss | #5E1A24 fill, #B23A48 rim | boss bar |
| rare | #53BCEB | Rare, XP, rare toast |
| epic | #8B50D8 | Epic |
| legendary / coin | #F4C84A | Legendary, coins, SURVIVED (open item: shared gold) |

Type: Cinzel Bold for titles and names, Noto Sans Regular / SemiBold / Bold for text and numbers.

| Role | Size (px at 1080 wide) |
|---|---|
| Screen title | 64–110 |
| Card / item name | 40–44 |
| Body, list rows | 36–40 |
| Descriptions, small info | 32 (minimum) |
| Bar labels | 36 Bold, 3 px ink outline |

Touch targets: 96 px minimum. Exception: the text-size buttons draw at 87 px; give them a 96 px hit area.

## 3. Components → export names

Sources are drawn at 2× display size. Export at 50 % into `assets/ui/v2/`.

| Figma component | Source cut | Export name |
|---|---|---|
| Button / Primary × Default, Pressed, Disabled | ui_v2_btn_primary{,_pressed,_disabled} | ui_btn_primary_default / _pressed / _disabled |
| Button / Secondary × states | ui_v2_btn_secondary{,…} | ui_btn_secondary_default / _pressed / _disabled |
| Panel / Iron | ui_v2_iron_panel | ui_panel_iron |
| Panel / Stone | ui_v2_stone_panel | ui_panel_stone |
| Upgrade card (tall) | ui_v2_card_frame | ui_card_tall |
| Wide upgrade card, shop row, item detail | ui_v2_card_wide | ui_card_wide |
| Bar (HP, XP, Boss), Slider track | ui_v2_bar_frame | ui_bar_frame |
| Tab / Selected, Unselected | ui_v2_tab_active / _idle | ui_tab_selected / ui_tab_idle |
| Currency chip | ui_v2_chip | ui_chip |
| Toggle track | ui_v2_toggle_track | ui_toggle_track |
| Knob (toggle, slider, joystick, close/pause/settings) | ui_v2_knob | ui_knob |
| Joystick base | ui_v2_joystick_base | ui_joystick_base |
| Toast | ui_v2_toast_frame | ui_toast_frame |
| Badge | ui_v2_badge | ui_badge |
| Parchment label | ui_v2_parchment_label | ui_label_parchment |
| Icon socket, equipment slot | ui_v2_icon_socket | ui_socket |
| Divider | ui_v2_divider | ui_divider |

Vector parts stay native (Godot draws them): rarity tint lines, selection glow and chevron, bar fills, toggle ON fill, underline, padlock, cross, pause bars, gear, check mark, boots placeholder, scrims, low-HP edge.

## 4. 9-slice margins (display px)

| Piece | Margins | Content padding |
|---|---|---|
| Iron / stone panel | 64 all sides | 48 |
| Tall card | 120 top and bottom, 40 sides | 32 |
| Wide card | 120 left (notch + socket), 40 right, 40 top and bottom | 32 |
| Buttons | 72 left and right caps | 24 |
| Bar frame | 40 caps | fill inset 32 × 29 |
| Tab, chip, toggle track | 48 caps | 16 |
| Toast | 140 left (tag), 40 right | 24 |

Never stretch rivets, chips or hatching. The wide card was mocked stretched to 400 px tall; the 9-slice removes that.

Inspector notes for the export step (2026-12-19; alpha checked by script: no magenta pixels, about 0.2 % soft edge on every cut):
- The active and idle tabs, the toggle track and the wide card have chips and bolts along their long edges. Set the stretch region in a plain stretch of each rail, or use axis stretch mode "tile" for the middle, so the marks are not smeared.
- Keep the wide card's arrow tip and icon socket entirely inside the fixed left margin (≥ 120 px display).
- Check the badge's light centre against an icon on the phone; tint it toward bone #E5E1D7 if it competes with the hero.

## 5. Open items

1. Equipment has no icons and only placeholder names (`EQ_*_NAME`). Inventory uses text and a boots outline until icons exist.
2. SURVIVED uses the same gold as coins and Legendary.
3. A long-name case is not mocked yet.
4. Camp uses a dimmed forest render, not a dedicated campsite illustration.

## 6. Wiring (next code task, needs its own plan)

- Export the cuts at 50 % to `assets/ui/v2/` with the names above and log them.
- Build a Godot `Theme` with `StyleBoxTexture` per piece (margins from §4) and swap the v1 frames.
- Rebuild the HUD, camp, level-up (stacked cards), pause, results, shop, inventory, settings and tutorial scenes to the frames in §1, with every string through `tr()`.
- Tests: scene smoke for each screen, text fits at 100 / 115 / 130 % text size.
