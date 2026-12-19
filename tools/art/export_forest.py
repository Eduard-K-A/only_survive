"""Export the approved Haunted Forest draft sources at phone-size for review."""

from pathlib import Path

from PIL import Image, ImageEnhance, ImageFilter


ROOT = Path(__file__).resolve().parents[2]
SOURCE = ROOT / "art_src/haunted_forest/raw"
OUTPUT = ROOT / "assets/biomes/haunted_forest"
PAD = 4
ALPHA_CUTOFF = 128
PROPS = {
    "tree": ("bio_forest_prop_tree_raw.png", 256),
    "roots": ("bio_forest_prop_roots_v2_raw.png", 128),
    "mushrooms": ("bio_forest_prop_mushrooms_v2_raw.png", 128),
    "lantern": ("bio_forest_prop_lantern_v2_raw.png", 256),
    "ruin": ("bio_forest_prop_ruin_v2_raw.png", 256),
    "stump": ("bio_forest_prop_stump_raw.png", 128),
    "reeds": ("bio_forest_prop_reeds_v2_raw.png", 128),
    "leaf_litter": ("bio_forest_prop_leaf_litter_raw.png", 256),
}


def export_prop(name: str, source_name: str, max_px: int) -> None:
    image = Image.open(SOURCE / source_name).convert("RGBA")
    alpha = image.getchannel("A").point(
        lambda value: value if value >= ALPHA_CUTOFF else 0
    )
    image.putalpha(alpha)
    bounds = alpha.getbbox()
    assert bounds is not None, source_name
    image = image.crop(bounds)
    content_px = max_px - PAD * 2
    size = tuple(max(1, round(axis * content_px / max(image.size))) for axis in image.size)
    image = image.resize(size, Image.Resampling.LANCZOS)
    if name == "mushrooms":
        image = ImageEnhance.Brightness(image).enhance(0.8)
    canvas = Image.new("RGBA", (size[0] + PAD * 2, size[1] + PAD * 2))
    canvas.alpha_composite(image, (PAD, PAD))
    canvas.save(OUTPUT / f"bio_forest_prop_{name}.png")


def main() -> None:
    OUTPUT.mkdir(parents=True, exist_ok=True)
    base = Image.open(SOURCE / "bio_forest_ground_v2_raw.png").convert("RGB")
    base = base.resize((1024, 1024), Image.Resampling.LANCZOS)
    base = Image.blend(base.filter(ImageFilter.GaussianBlur(90)), base, 0.05)
    detail = Image.open(SOURCE / "bio_forest_ground_v3_raw.png").convert("RGB")
    detail = detail.resize((1024, 1024), Image.Resampling.LANCZOS)
    detail = detail.filter(ImageFilter.GaussianBlur(9))
    ground = Image.blend(base, detail, 0.4)
    ground.save(OUTPUT / "bio_forest_ground.png")
    scatter = Image.open(SOURCE / "bio_forest_ground_scatter_raw.png").convert("RGBA")
    bounds = scatter.getchannel("A").getbbox()
    assert bounds is not None
    scatter = scatter.crop(bounds)
    scatter = scatter.resize((420, round(scatter.height * 420 / scatter.width)), Image.Resampling.LANCZOS)
    scatter.putalpha(scatter.getchannel("A").point(lambda value: round(value * 0.55)))
    scatter.save(OUTPUT / "bio_forest_ground_scatter.png")
    fog = Image.open(SOURCE / "bio_forest_ambient_fog_v2_raw.png").convert("RGBA")
    fog = fog.resize((1080, 1920), Image.Resampling.LANCZOS)
    fog.putalpha(fog.getchannel("A").point(lambda value: round(value * 0.2)))
    fog.save(OUTPUT / "bio_forest_ambient_fog.png")
    for name, (source_name, max_px) in PROPS.items():
        export_prop(name, source_name, max_px)


if __name__ == "__main__":
    main()
