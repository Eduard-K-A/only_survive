"""Assemble Frozen Tundra review previews: tile grid, prop sheet, three layouts with actors."""

import random
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
KIT = ROOT / "assets/biomes/frozen_tundra"
OUT = ROOT / "art_src/frozen_tundra/previews"
WIDTH, HEIGHT = 1080, 1920
ACTOR_SCALE = 0.5
SEED = 7
CROWD = 14
MIN_GAP_PX = 150  # chasers kept apart so each silhouette can be judged
LAYOUTS = {
    "a_snowfield": [
        ("ice_cliff", 150, 220), ("boulder", 930, 260), ("crystal", 960, 560),
        ("dead_shrub", 940, 1000), ("boulder", 120, 1250), ("dead_shrub", 110, 1700),
        ("boulder", 930, 1720),
    ],
    "b_cavern": [
        ("icicle_column", 110, 260), ("icicle_column", 970, 300), ("crystal", 90, 820),
        ("crystal", 990, 1050), ("icicle_column", 100, 1500), ("boulder", 960, 1760),
    ],
    "c_fortress": [
        ("ice_cliff", 160, 200), ("barrels", 930, 760), ("crystal", 980, 260),
        ("urn", 170, 1690), ("well", 910, 1700), ("boulder", 110, 1000),
    ],
}


def load(name: str) -> Image.Image:
    return Image.open(KIT / f"bio_tundra_{name}.png").convert("RGBA")


def paste(canvas: Image.Image, sprite: Image.Image, cx: int, cy: int) -> None:
    canvas.alpha_composite(sprite, (cx - sprite.width // 2, cy - sprite.height // 2))


def ground(width: int, height: int) -> Image.Image:
    tile = load("ground")
    canvas = Image.new("RGBA", (width, height))
    for y in range(0, height, tile.height):
        for x in range(0, width, tile.width):
            canvas.alpha_composite(tile, (x, y))
    return canvas


def actor(path: str) -> Image.Image:
    image = Image.open(ROOT / path).convert("RGBA")
    return image.resize(
        (round(image.width * ACTOR_SCALE), round(image.height * ACTOR_SCALE)),
        Image.Resampling.LANCZOS,
    )


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    rng = random.Random(SEED)
    ground(2048, 2048).save(OUT / "bio_tundra_tile_grid.png")
    sheet = ground(4 * 280, 2 * 300)
    for i, name in enumerate(["boulder", "ice_cliff", "dead_shrub", "crystal", "icicle_column", "barrels", "urn", "well"]):
        paste(sheet, load(f"prop_{name}"), 140 + (i % 4) * 280, 150 + (i // 4) * 300)
    sheet.save(OUT / "bio_tundra_props_sheet.png")
    scatter = load("ground_scatter")
    hero = actor("assets/characters/hero/chr_hero_idle_00.png")
    chaser = actor("assets/enemies/chaser/enm_chaser_move_00.png")
    tank = actor("assets/enemies/tank/enm_tank_walk_00.png")
    for layout, props in LAYOUTS.items():
        canvas = ground(WIDTH, HEIGHT)
        for _ in range(3):
            paste(canvas, scatter, rng.randint(200, 880), rng.randint(300, 1600))
        for name, x, y in props:
            paste(canvas, load(f"prop_{name}"), x, y)
        placed: list[tuple[int, int]] = [(WIDTH // 2, HEIGHT // 2), (760, 1250)]
        while len(placed) < CROWD + 2:
            spot = (rng.randint(200, 880), rng.randint(350, 1600))
            if all(abs(spot[0] - x) + abs(spot[1] - y) > MIN_GAP_PX for x, y in placed):
                placed.append(spot)
                paste(canvas, chaser, *spot)
        paste(canvas, tank, 760, 1250)
        paste(canvas, hero, WIDTH // 2, HEIGHT // 2)
        canvas.convert("RGB").save(OUT / f"bio_tundra_assembled_{layout}.png")


if __name__ == "__main__":
    main()
