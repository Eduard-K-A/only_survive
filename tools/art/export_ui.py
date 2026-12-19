"""Export the approved UI kit art (A-032 icons, A-033 frames) at game size.

Frames: art_src/ui/cut/*.png scaled so the 9-slice margins land at the sizes in
resources/ui/ui_kit.tres (balance_data.md "UI kit"), written to assets/ui/.
Icons: art_src/icons/cut/*.png scaled to ICON_PX, written to assets/icons/.

Usage: python3 -I tools/art/export_ui.py
"""
import glob
import os

from PIL import Image

ICON_PX = 128
CURRENCY_PX = 64
# Card rim pixels are lighter than this (0-255); the fill and ink are darker.
RIM_MIN_VALUE = 120
# name: (scale from the cut source, source 9-slice margin in px)
FRAMES = {
    "ui_frame_panel": (0.6, 56),
    "ui_frame_card": (0.6, 60),
    "ui_btn_default": (0.58, 60),
    "ui_btn_pressed": (0.58, 60),
    "ui_btn_disabled": (0.58, 60),
    "ui_frame_bar": (0.25, 44),
}


def main() -> None:
    os.makedirs("assets/ui", exist_ok=True)
    os.makedirs("assets/icons", exist_ok=True)
    for name, (scale, margin) in FRAMES.items():
        im = Image.open(f"art_src/ui/cut/{name}.png").convert("RGBA")
        size = (round(im.width * scale), round(im.height * scale))
        im.resize(size, Image.LANCZOS).save(f"assets/ui/{name}.png")
        print(f"{name}: {size[0]}x{size[1]}, margin {round(margin * scale)} px")
    # Rim-only copy of the card frame, tinted per rarity in game: keep the light rim pixels.
    card = Image.open("assets/ui/ui_frame_card.png")
    px = card.load()
    for y in range(card.height):
        for x in range(card.width):
            r, g, b, a = px[x, y]
            if (r + g + b) / 3 < RIM_MIN_VALUE:
                px[x, y] = (0, 0, 0, 0)
    card.save("assets/ui/ui_frame_card_rim.png")
    for path in sorted(glob.glob("art_src/icons/cut/ico_*.png")):
        im = Image.open(path).convert("RGBA").resize((ICON_PX, ICON_PX), Image.LANCZOS)
        im.save(f"assets/icons/{os.path.basename(path)}")
    # HUD currency icons from the approved pickup cut-outs (A-027).
    for kind in ("coin", "diamond"):
        im = Image.open(f"art_src/pickups/cut/pck_{kind}.png").convert("RGBA")
        im = im.crop(im.getbbox())
        im.thumbnail((CURRENCY_PX, CURRENCY_PX), Image.LANCZOS)
        im.save(f"assets/icons/ico_cur_{kind}.png")
    print("icons:", len(glob.glob("assets/icons/ico_*.png")))


if __name__ == "__main__":
    main()
