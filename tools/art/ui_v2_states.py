"""Derive pressed and disabled button states for UI kit v2 from the approved default art.

Pressed: darker face and a 6 px drop (the button sinks). Disabled: no colour, darker, slightly
transparent, so the lantern rim cannot read as an action.
"""

from pathlib import Path

from PIL import Image, ImageEnhance

ROOT = Path(__file__).resolve().parents[2]
CUT = ROOT / "art_src/ui_v2/cut"
PRESSED_BRIGHTNESS = 0.55
PRESSED_DROP_PX = 12
DISABLED_BRIGHTNESS = 0.6
DISABLED_ALPHA = 0.85


def pressed(image: Image.Image) -> Image.Image:
    alpha = image.getchannel("A")
    dark = ImageEnhance.Brightness(image).enhance(PRESSED_BRIGHTNESS)
    dark.putalpha(alpha)
    out = Image.new("RGBA", (image.width, image.height + PRESSED_DROP_PX))
    out.alpha_composite(dark, (0, PRESSED_DROP_PX))
    return out


def disabled(image: Image.Image) -> Image.Image:
    alpha = image.getchannel("A").point(lambda v: round(v * DISABLED_ALPHA))
    grey = ImageEnhance.Brightness(ImageEnhance.Color(image).enhance(0.0)).enhance(DISABLED_BRIGHTNESS)
    grey.putalpha(alpha)
    out = Image.new("RGBA", (image.width, image.height + PRESSED_DROP_PX))
    out.alpha_composite(grey, (0, 0))
    return out


def main() -> None:
    for name in ("btn_primary", "btn_secondary"):
        image = Image.open(CUT / f"ui_v2_{name}.png").convert("RGBA")
        pressed(image).save(CUT / f"ui_v2_{name}_pressed.png")
        disabled(image).save(CUT / f"ui_v2_{name}_disabled.png")


if __name__ == "__main__":
    main()
