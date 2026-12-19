"""Cut out and export the Frozen Tundra kit at game size for review (art plan step 8.3).

Same pipeline as the Desert kit: soft-wrapped ground tile, magenta-keyed props, a faint tinted
scatter sheet. The frozen-pond decal was cut (review: it read as an attack ring).
"""

import sys
from pathlib import Path

from PIL import Image, ImageEnhance

sys.path.insert(0, str(Path(__file__).resolve().parent))
from export_desert import decal, fit, soften  # noqa: E402
from magenta import key_magenta  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art_src/frozen_tundra/raw"
OUTPUT = ROOT / "assets/biomes/frozen_tundra"
GROUND_PX = 1024
SCATTER_PX = 420
SCATTER_ALPHA = 0.35
SCATTER_TINT = (70, 76, 86)  # chips and snow pulled to the ground blue-gray, not pickup white
SCATTER_TINT_MIX = 0.5
# Per-prop colour and brightness factors (inspector: broad cyan ice faces compete with XP).
MUTE = {"crystal": (0.35, 0.95), "icicle_column": (0.4, 0.9)}
PROPS = {
    "boulder": 240,
    "ice_cliff": 300,
    "dead_shrub": 200,
    "crystal": 180,
    "icicle_column": 260,
    "barrels": 200,
    "urn": 240,
    "well": 260,
}


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    ground = Image.open(SOURCE / "bio_tundra_ground_raw.png").convert("RGB")
    ground = soften(ground.resize((GROUND_PX, GROUND_PX), Image.Resampling.LANCZOS))
    ground.save(OUTPUT / "bio_tundra_ground.png")
    scatter = decal(
        key_magenta(Image.open(SOURCE / "bio_tundra_ground_scatter_raw.png")), SCATTER_PX, SCATTER_ALPHA
    )
    tint = Image.new("RGBA", scatter.size, SCATTER_TINT + (255,))
    tinted = Image.blend(scatter, tint, SCATTER_TINT_MIX)
    tinted.putalpha(scatter.getchannel("A"))
    tinted.save(OUTPUT / "bio_tundra_ground_scatter.png")
    for name, max_px in PROPS.items():
        prop = key_magenta(Image.open(SOURCE / f"bio_tundra_prop_{name}_raw.png"))
        if name in MUTE:
            colour, brightness = MUTE[name]
            alpha = prop.getchannel("A")
            prop = ImageEnhance.Brightness(ImageEnhance.Color(prop).enhance(colour)).enhance(brightness)
            prop.putalpha(alpha)
        fit(prop, max_px).save(OUTPUT / f"bio_tundra_prop_{name}.png")


if __name__ == "__main__":
    main()
