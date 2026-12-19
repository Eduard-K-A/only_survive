"""Export the approved UI kit v2 cuts (A-038..A-040) at game size.

Sources in art_src/ui_v2/cut/ are drawn at 2x display size; they are halved and written
to assets/ui/v2/ with the names in docs/ui_kit/ui_v2_handoff.md section 3.

Usage: python3 -I tools/art/ui_v2_export.py
"""
import os

from PIL import Image

SCALE = 0.5
SRC = "art_src/ui_v2/cut"
DST = "assets/ui/v2"
# export name: source cut name
NAMES = {
    "ui_btn_primary_default": "ui_v2_btn_primary",
    "ui_btn_primary_pressed": "ui_v2_btn_primary_pressed",
    "ui_btn_primary_disabled": "ui_v2_btn_primary_disabled",
    "ui_btn_secondary_default": "ui_v2_btn_secondary",
    "ui_btn_secondary_pressed": "ui_v2_btn_secondary_pressed",
    "ui_btn_secondary_disabled": "ui_v2_btn_secondary_disabled",
    "ui_panel_iron": "ui_v2_iron_panel",
    "ui_panel_stone": "ui_v2_stone_panel",
    "ui_card_tall": "ui_v2_card_frame",
    "ui_card_wide": "ui_v2_card_wide",
    "ui_bar_frame": "ui_v2_bar_frame",
    "ui_tab_selected": "ui_v2_tab_active",
    "ui_tab_idle": "ui_v2_tab_idle",
    "ui_chip": "ui_v2_chip",
    "ui_toggle_track": "ui_v2_toggle_track",
    "ui_knob": "ui_v2_knob",
    "ui_joystick_base": "ui_v2_joystick_base",
    "ui_toast_frame": "ui_v2_toast_frame",
    "ui_badge": "ui_v2_badge",
    "ui_label_parchment": "ui_v2_parchment_label",
    "ui_socket": "ui_v2_icon_socket",
    "ui_divider": "ui_v2_divider",
}


def main() -> None:
    os.makedirs(DST, exist_ok=True)
    for name, src in NAMES.items():
        im = Image.open(f"{SRC}/{src}.png").convert("RGBA")
        size = (round(im.width * SCALE), round(im.height * SCALE))
        im.resize(size, Image.LANCZOS).save(f"{DST}/{name}.png", optimize=True)
        print(f"{name}: {size[0]}x{size[1]}")


if __name__ == "__main__":
    main()
