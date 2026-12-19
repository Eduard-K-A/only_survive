"""Cut out and export the Ruined Kingdom kit at game size for review (art plan step 8.2).

Same pipeline as the Desert kit: soft-wrapped ground tile, magenta-keyed props, a faint tinted
scatter sheet and a flagstone decal for the courtyard layout.
"""

import sys
from pathlib import Path

from PIL import Image, ImageEnhance

sys.path.insert(0, str(Path(__file__).resolve().parent))
from export_desert import decal, fit, soften  # noqa: E402
from magenta import key_magenta  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art_src/ruined_kingdom/raw"
OUTPUT = ROOT / "assets/biomes/ruined_kingdom"
GROUND_PX = 1024
SCATTER_PX = 420
SCATTER_ALPHA = 0.35
SCATTER_TINT = (96, 82, 70)  # rubble and tile pulled to a dull earth tone, not pickup white
SCATTER_TINT_MIX = 0.5
FLAGSTONES_PX = 420
FLAGSTONES_ALPHA = 0.5
# Per-prop colour and brightness factors (review: the dead tree read too warm).
MUTE = {"dead_tree": (0.7, 0.85)}
PROPS = {
    "wall": 300,
    "tower": 280,
    "fountain": 240,
    "cottage": 300,
    "well": 220,
    "mausoleum": 300,
    "tombs": 220,
    "dead_tree": 280,
}


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    ground = Image.open(SOURCE / "bio_ruined_ground_raw.png").convert("RGB")
    ground = soften(ground.resize((GROUND_PX, GROUND_PX), Image.Resampling.LANCZOS))
    ground.save(OUTPUT / "bio_ruined_ground.png")
    scatter = decal(
        key_magenta(Image.open(SOURCE / "bio_ruined_ground_scatter_raw.png")), SCATTER_PX, SCATTER_ALPHA
    )
    tint = Image.new("RGBA", scatter.size, SCATTER_TINT + (255,))
    tinted = Image.blend(scatter, tint, SCATTER_TINT_MIX)
    tinted.putalpha(scatter.getchannel("A"))
    tinted.save(OUTPUT / "bio_ruined_ground_scatter.png")
    decal(
        key_magenta(Image.open(SOURCE / "bio_ruined_ground_flagstones_raw.png")),
        FLAGSTONES_PX,
        FLAGSTONES_ALPHA,
    ).save(OUTPUT / "bio_ruined_ground_flagstones.png")
    for name, max_px in PROPS.items():
        prop = key_magenta(Image.open(SOURCE / f"bio_ruined_prop_{name}_raw.png"))
        if name in MUTE:
            colour, brightness = MUTE[name]
            alpha = prop.getchannel("A")
            prop = ImageEnhance.Brightness(ImageEnhance.Color(prop).enhance(colour)).enhance(brightness)
            prop.putalpha(alpha)
        fit(prop, max_px).save(OUTPUT / f"bio_ruined_prop_{name}.png")


if __name__ == "__main__":
    main()
