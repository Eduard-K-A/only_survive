"""Preview the arena border at game scale: the top-left and bottom-right arena corners as the
phone camera sees them when the hero stands at the edge (art plan 8a)."""

from pathlib import Path

from PIL import Image, ImageOps

ROOT = Path(__file__).resolve().parents[2]
BIOMES = {
    "forest": ("assets/biomes/haunted_forest", "art_src/haunted_forest/previews"),
    "desert": ("assets/biomes/desert_wasteland", "art_src/desert_wasteland/previews"),
    "ruined": ("assets/biomes/ruined_kingdom", "art_src/ruined_kingdom/previews"),
    "tundra": ("assets/biomes/frozen_tundra", "art_src/frozen_tundra/previews"),
}
VIEW_W, VIEW_H = 1080, 1920
ARENA = 3000
OUTSIDE = 0.7  # share of the band depth that lies outside the playable rect
INK = (23, 23, 25, 255)
HERO_SCALE = 0.5
SEAM_PX = 48  # strips overlap their neighbour by this much (export_border.py)


def world(kit: Path, key: str) -> Image.Image:
    """The whole arena plus its border band, drawn at game scale."""
    tops = [Image.open(kit / f"bio_{key}_border_{n}.png").convert("RGBA") for n in ("top", "top_b")]
    sides = [Image.open(kit / f"bio_{key}_border_{n}.png").convert("RGBA") for n in ("side", "side_b")]
    top, side = tops[0], sides[0]
    bottom = Image.open(kit / f"bio_{key}_border_bottom.png").convert("RGBA")
    c_top = Image.open(kit / f"bio_{key}_border_corner_top.png").convert("RGBA")
    c_bot = Image.open(kit / f"bio_{key}_border_corner_bottom.png").convert("RGBA")
    out = round(top.height * OUTSIDE)
    size = ARENA + out * 2
    canvas = Image.new("RGBA", (size, size), INK)
    ground = Image.open(kit / f"bio_{key}_ground.png").convert("RGBA")
    # The ground runs under the band too, so the ragged inner edges show ground, not black.
    for y in range(0, size, ground.height):
        for x in range(0, size, ground.width):
            canvas.alpha_composite(ground, (x, y))
    canvas = canvas.crop((0, 0, size, size))
    # Versions alternate along each edge; the right side starts on the other version.
    step = top.width - SEAM_PX
    for i, x in enumerate(range(0, size, step)):
        canvas.alpha_composite(tops[i % 2], (x, 0))
        canvas.alpha_composite(bottom, (x, size - bottom.height))
    for i, y in enumerate(range(0, size, side.height - SEAM_PX)):
        canvas.alpha_composite(sides[i % 2], (0, y))
        right = ImageOps.mirror(sides[(i + 1) % 2])
        canvas.alpha_composite(right, (size - right.width, y))
    canvas.alpha_composite(c_top, (0, 0))
    canvas.alpha_composite(ImageOps.mirror(c_top), (size - c_top.width, 0))
    canvas.alpha_composite(c_bot, (0, size - c_bot.height))
    canvas.alpha_composite(ImageOps.mirror(c_bot), (size - c_bot.width, size - c_bot.height))
    return canvas


def main() -> None:
    hero = Image.open(ROOT / "assets/characters/hero/chr_hero_idle_00.png").convert("RGBA")
    hero = hero.resize((round(hero.width * HERO_SCALE), round(hero.height * HERO_SCALE)))
    for key, (kit, previews) in BIOMES.items():
        w = world(ROOT / kit, key)
        shots = []
        for name, (x, y) in {"top_left": (0, 0), "bottom_right": (w.width - VIEW_W, w.height - VIEW_H)}.items():
            view = w.crop((x, y, x + VIEW_W, y + VIEW_H))
            view.alpha_composite(hero, (VIEW_W // 2 - hero.width // 2, VIEW_H // 2 - hero.height // 2))
            view.convert("RGB").save(ROOT / previews / f"bio_{key}_border_{name}.png")
            shots.append(view)
        strip = Image.new("RGB", (VIEW_W * 2 + 20, VIEW_H), (60, 60, 60))
        for i, s in enumerate(shots):
            strip.paste(s.convert("RGB"), (i * (VIEW_W + 20), 0))
        strip.save(ROOT / previews / f"bio_{key}_border_preview.png")


if __name__ == "__main__":
    main()
