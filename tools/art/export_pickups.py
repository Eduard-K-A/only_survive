"""Pack the approved pickup animation frames (A-028) into one atlas and write PickupArt data.

Every frame is scaled so the idle rest frame is twice its on-screen height (2x export), then
shelf-packed into assets/pickups/pck_atlas.png. resources/pickups/pickup_art.tres lists, per clip,
the frame UV rects (x, y, w, h in 0..1) and the quad size in world px (half the cell size).

Usage: python3 -I tools/art/export_pickups.py
"""
import glob
import os

from PIL import Image

SRC = "art_src/pickups/anim"
ATLAS = "assets/pickups/pck_atlas.png"
TRES = "resources/pickups/pickup_art.tres"
MAX_W = 2048
GAP = 2
# On-screen height of each pickup's rest frame (balance_data.md "Pickup sprites").
HEIGHTS = {
    "xp_s": 28, "xp_m": 36, "xp_l": 46, "coin": 34, "diamond": 38, "heal": 44,
    "item_common": 40, "item_rare": 48, "item_epic": 58, "chest": 64,
}
CLIPS = ("idle", "land", "magnet")


def main() -> None:
    cells = []  # (clip name, frame index, image)
    quads = {}
    for pid, h in HEIGHTS.items():
        rest = Image.open(f"{SRC}/pck_{pid}_idle_00.png")
        box = rest.getbbox()
        k = 2 * h / (box[3] - box[1])
        side = round(rest.width * k)
        side += side % 2
        quads[pid] = side / 2
        for clip in CLIPS:
            for i, f in enumerate(sorted(glob.glob(f"{SRC}/pck_{pid}_{clip}_[0-9][0-9].png"))):
                img = Image.open(f).convert("RGBA").resize((side, side), Image.LANCZOS)
                cells.append((f"{pid}_{clip}", i, img))
    # shelf packing, tallest first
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
    height = y + shelf
    height = 1 << (height - 1).bit_length()
    atlas = Image.new("RGBA", (MAX_W, height))
    for i, (x0, y0) in pos.items():
        atlas.alpha_composite(cells[i][2], (x0, y0))
    os.makedirs(os.path.dirname(ATLAS), exist_ok=True)
    atlas.save(ATLAS)
    rects = {}
    for i, (name, idx, im) in enumerate(cells):
        x0, y0 = pos[i]
        rects.setdefault(name, {})[idx] = (x0 / MAX_W, y0 / height, im.width / MAX_W, im.height / height)
    os.makedirs(os.path.dirname(TRES), exist_ok=True)
    clip_lines = []
    for name in sorted(rects):
        vals = ", ".join(f"{v:.6f}" for idx in sorted(rects[name]) for v in rects[name][idx])
        clip_lines.append(f'&"{name}": PackedVector4Array({vals})')
    quad_lines = [f'&"{pid}": {quads[pid]:.1f}' for pid in HEIGHTS]
    with open(TRES, "w") as fh:
        fh.write('[gd_resource type="Resource" script_class="PickupArt" load_steps=3 format=3]\n\n')
        fh.write('[ext_resource type="Script" path="res://scripts/data/pickup_art.gd" id="1_script"]\n')
        fh.write(f'[ext_resource type="Texture2D" path="res://{ATLAS}" id="2_atlas"]\n\n')
        fh.write("[resource]\nscript = ExtResource(\"1_script\")\natlas = ExtResource(\"2_atlas\")\n")
        fh.write("clips = {\n" + ",\n".join(clip_lines) + "\n}\n")
        fh.write("quad_px = {\n" + ",\n".join(quad_lines) + "\n}\n")
    print(f"atlas {MAX_W}x{height}, {len(cells)} frames, {len(rects)} clips")


if __name__ == "__main__":
    main()
