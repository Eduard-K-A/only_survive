"""Pack the approved combat effects (A-030) into one atlas and write VfxArt data.

Each clip is scaled so its canvas's longest side is twice its game size (2x export), then
shelf-packed into assets/vfx/vfx_atlas.png. resources/vfx/vfx_art.tres lists per clip the frame UV
rects (x, y, w, h in 0..1) and the drawn size in world px (half the exported size).

Usage: python3 -I tools/art/export_vfx.py
"""
import glob
import os

from PIL import Image

SRC = "art_src/vfx/anim"
ATLAS = "assets/vfx/vfx_atlas.png"
TRES = "resources/vfx/vfx_art.tres"
MAX_W = 2048
GAP = 2
# Longest side on screen in px at scale 1 (balance_data.md "Combat effects").
GAME_PX = {
    "bolt_fly": 56, "bolt_muzzle": 56, "bolt_impact": 96, "hit_spark": 44, "death_dust": 96,
    "heal": 128, "level_up": 256, "rare_sparkle": 80, "biome_wipe": 512, "elite_warn": 1.0,
    "boss_warn": 1.0,
}
# Ground rings are sized at runtime from the enemy's radius; export them at a fixed 384 px.
RING_EXPORT_PX = 256
# Export cap so the atlas fits phones (at most 2048x4096); big clips are drawn larger than exported.
EXPORT_CAP_PX = {"biome_wipe": 384}
DEFAULT_CAP_PX = 224


def main() -> None:
    cells = []
    sizes = {}
    for clip, game in GAME_PX.items():
        files = sorted(glob.glob(f"{SRC}/vfx_{clip}_[0-9][0-9].png"))
        first = Image.open(files[0])
        target = RING_EXPORT_PX if game == 1.0 else min(2 * game, EXPORT_CAP_PX.get(clip, DEFAULT_CAP_PX))
        k = target / max(first.size)
        w, h = round(first.width * k), round(first.height * k)
        sizes[clip] = (game * w / max(w, h), game * h / max(w, h))
        for i, f in enumerate(files):
            cells.append((clip, i, Image.open(f).convert("RGBA").resize((w, h), Image.LANCZOS)))
    order = sorted(range(len(cells)), key=lambda i: -cells[i][2].height)
    x = y = shelf = 0
    pos = {}
    for i in order:
        im = cells[i][2]
        if x + im.width > MAX_W:
            x, y, shelf = 0, y + shelf + GAP, 0
        pos[i] = (x, y)
        x += im.width + GAP
        shelf = max(shelf, im.height)
    height = 1 << (y + shelf - 1).bit_length()
    atlas = Image.new("RGBA", (MAX_W, height))
    for i, (x0, y0) in pos.items():
        atlas.alpha_composite(cells[i][2], (x0, y0))
    os.makedirs(os.path.dirname(ATLAS), exist_ok=True)
    atlas.save(ATLAS)
    rects = {}
    for i, (clip, idx, im) in enumerate(cells):
        x0, y0 = pos[i]
        rects.setdefault(clip, {})[idx] = (x0 / MAX_W, y0 / height, im.width / MAX_W, im.height / height)
    os.makedirs(os.path.dirname(TRES), exist_ok=True)
    clip_lines = []
    for clip in GAME_PX:
        vals = ", ".join(f"{v:.6f}" for idx in sorted(rects[clip]) for v in rects[clip][idx])
        clip_lines.append(f'&"{clip}": PackedVector4Array({vals})')
    size_lines = [f'&"{c}": Vector2({sizes[c][0]:.3f}, {sizes[c][1]:.3f})' for c in GAME_PX]
    with open(TRES, "w") as fh:
        fh.write('[gd_resource type="Resource" script_class="VfxArt" load_steps=3 format=3]\n\n')
        fh.write('[ext_resource type="Script" path="res://scripts/data/vfx_art.gd" id="1_script"]\n')
        fh.write(f'[ext_resource type="Texture2D" path="res://{ATLAS}" id="2_atlas"]\n\n')
        fh.write('[resource]\nscript = ExtResource("1_script")\natlas = ExtResource("2_atlas")\n')
        fh.write("clips = {\n" + ",\n".join(clip_lines) + "\n}\n")
        fh.write("sizes = {\n" + ",\n".join(size_lines) + "\n}\n")
    print(f"atlas {MAX_W}x{height}, {len(cells)} frames")


if __name__ == "__main__":
    main()
