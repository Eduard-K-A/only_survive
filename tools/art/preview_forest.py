"""Assemble Haunted Forest art and real sprite frames for Stage A review."""

from pathlib import Path
import random
import subprocess

from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[2]
KIT = ROOT / "assets/biomes/haunted_forest"
PREVIEWS = ROOT / "art_src/haunted_forest/previews"
WIDTH, HEIGHT = 1080, 1920
FPS = 6
SECONDS = 10
HERO_AT = (WIDTH // 2, HEIGHT // 2)
ENEMY_FILES = {
    "chaser": ("chaser/enm_chaser_move", 6),
    "runner": ("runner/enm_runner_run", 8),
    "tank": ("tank/enm_tank_walk", 6),
    "elite": ("elite/enm_elite_walk", 6),
}
MIX = ["chaser"] * 105 + ["runner"] * 30 + ["tank"] * 12 + ["elite"] * 3
PROPS = {
    "a_dense": [
        ("tree", 0, 0), ("tree", 830, 10), ("tree", 0, 1590), ("tree", 830, 1590),
        ("roots", 10, 650), ("roots", 930, 1050),
        ("mushrooms", 100, 320), ("mushrooms", 850, 1450),
        ("lantern", 0, 1050), ("lantern", 820, 420),
    ],
    "b_ruins": [
        ("tree", 0, 0), ("tree", 830, 1590),
        ("ruin", 0, 480), ("ruin", 820, 850), ("ruin", 30, 1550),
        ("roots", 930, 180), ("mushrooms", 50, 1220),
    ],
    "c_swamp": [
        ("tree", 0, 0), ("tree", 830, 1590),
        ("stump", 0, 650), ("stump", 940, 950),
        ("reeds", 40, 300), ("reeds", 920, 450),
        ("reeds", 35, 1450), ("reeds", 930, 1650),
        ("roots", 0, 1100), ("mushrooms", 850, 1300),
    ],
}
SCATTER = {
    "a_dense": [(120, 40), (690, 290), (5, 1390), (690, 1750), (135, 720), (760, 1000)],
    "b_ruins": [(120, 110), (710, 1400), (55, 760), (810, 410)],
    "c_swamp": [(85, 100), (700, 1580), (70, 940), (760, 510)],
}


def paste_at(canvas: Image.Image, sprite: Image.Image, center: tuple[int, int]) -> None:
    canvas.alpha_composite(sprite, (center[0] - sprite.width // 2, center[1] - sprite.height // 2))


def background(layout: str) -> Image.Image:
    ground = Image.open(KIT / "bio_forest_ground.png").convert("RGBA")
    canvas = Image.new("RGBA", (WIDTH, HEIGHT))
    for y in range(0, HEIGHT, ground.height):
        for x in range(0, WIDTH, ground.width):
            canvas.alpha_composite(ground, (x, y))
    scatter = Image.open(KIT / "bio_forest_ground_scatter.png").convert("RGBA")
    scatter = scatter.resize((int(scatter.width * 0.6), int(scatter.height * 0.6)), Image.Resampling.LANCZOS)
    scatter.putalpha(scatter.getchannel("A").point(lambda alpha: int(alpha * 0.65)))
    for index, (x, y) in enumerate(SCATTER[layout]):
        decal = scatter if index % 2 == 0 else scatter.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        canvas.alpha_composite(decal, (x, y))
    for name, x, y in PROPS[layout]:
        prop = Image.open(KIT / f"bio_forest_prop_{name}.png").convert("RGBA")
        canvas.alpha_composite(prop, (x, y))
    return canvas


def actors() -> list[tuple[str, int, int, int]]:
    rng = random.Random(1729)
    result = []
    for kind in MIX:
        for attempt in range(10000):
            x, y = rng.randrange(45, WIDTH - 45), rng.randrange(130, HEIGHT - 100)
            if (x - HERO_AT[0]) ** 2 + (y - HERO_AT[1]) ** 2 <= 180**2:
                continue
            if all((x - other_x) ** 2 + (y - other_y) ** 2 >= 80**2 for _, other_x, other_y, _ in result):
                result.append((kind, x, y, rng.randrange(8)))
                break
        else:
            raise RuntimeError(f"Could not place all {len(MIX)} enemies: stopped at {len(result)}")
    return result


def frames() -> dict[str, list[Image.Image]]:
    result = {}
    for kind, (pattern, count) in ENEMY_FILES.items():
        result[kind] = []
        for index in range(count):
            image = Image.open(ROOT / f"assets/enemies/{pattern}_{index:02}.png").convert("RGBA")
            result[kind].append(image.resize((image.width // 2, image.height // 2), Image.Resampling.LANCZOS))
    return result


def render(base: Image.Image, crowd: list[tuple[str, int, int, int]], sprites: dict[str, list[Image.Image]], frame: int) -> Image.Image:
    canvas = base.copy()
    for kind, x, y, phase in crowd:
        sequence = sprites[kind]
        paste_at(canvas, sequence[(frame + phase) % len(sequence)], (x, y))
    hero = Image.open(ROOT / "assets/characters/hero/chr_hero_run_00.png").convert("RGBA")
    hero = hero.resize((hero.width // 2, hero.height // 2), Image.Resampling.LANCZOS)
    paste_at(canvas, hero, HERO_AT)
    draw = ImageDraw.Draw(canvas)
    for x, y in ((400, 830), (690, 900), (420, 1100), (630, 1120)):
        draw.polygon(((x, y - 15), (x + 12, y), (x, y + 15), (x - 12, y)), fill="#53BCEB")
    draw.rectangle((25, 22, 1055, 48), fill="#171719")
    draw.rectangle((35, 29, 320, 41), fill="#D94343")
    draw.rectangle((25, 58, 1055, 84), fill="#171719")
    draw.rectangle((35, 65, 720, 77), fill="#53BCEB")
    return canvas


def main() -> None:
    PREVIEWS.mkdir(parents=True, exist_ok=True)
    tile = Image.open(KIT / "bio_forest_ground.png").convert("RGBA")
    grid = Image.new("RGBA", (tile.width * 3, tile.height * 4))
    for y in range(4):
        for x in range(3):
            grid.alpha_composite(tile, (x * tile.width, y * tile.height))
    grid.save(PREVIEWS / "bio_forest_tile_grid.png")
    alpha_check = Image.new("RGBA", (256 * 3, 256), "#85868A")
    for index, name in enumerate(("roots", "reeds", "ruin")):
        prop = Image.open(KIT / f"bio_forest_prop_{name}.png").convert("RGBA")
        alpha_check.alpha_composite(prop, (index * 256 + (256 - prop.width) // 2, 40))
    alpha_check.save(PREVIEWS / "bio_forest_alpha_check.png")
    scatter = Image.open(KIT / "bio_forest_ground_scatter.png").convert("RGBA")
    scatter_check = Image.new("RGBA", (840, 256), "#85868A")
    scatter_check.alpha_composite(tile.crop((0, 0, 420, 256)), (420, 0))
    for x in (0, 420):
        scatter_check.alpha_composite(scatter, (x, (256 - scatter.height) // 2))
    scatter_check.save(PREVIEWS / "bio_forest_scatter_alpha_check.png")
    for layout in PROPS:
        background(layout).save(PREVIEWS / f"bio_forest_assembled_{layout}.png")
    base = background("a_dense")
    crowd = actors()
    sprites = frames()
    render(base, crowd, sprites, 0).save(PREVIEWS / "bio_forest_crowd_150.png")
    command = [
        "ffmpeg", "-y", "-v", "error", "-f", "rawvideo", "-pix_fmt", "rgb24",
        "-s", f"{WIDTH}x{HEIGHT}", "-r", str(FPS), "-i", "-", "-c:v", "libx264",
        "-pix_fmt", "yuv420p", str(PREVIEWS / "bio_forest_crowd_150_10s.mp4"),
    ]
    with subprocess.Popen(command, stdin=subprocess.PIPE) as process:
        assert process.stdin is not None
        for index in range(FPS * SECONDS):
            process.stdin.write(render(base, crowd, sprites, index).convert("RGB").tobytes())
        process.stdin.close()
        assert process.wait() == 0


if __name__ == "__main__":
    main()
