"""Contact sheet of every VFX clip on the Haunted Forest ground, plus magenta and halo counts.
Usage: python3 -I art_src/vfx/prompts/contact.py <ground.png> <out.png>
"""
import glob
import sys

import numpy as np
from PIL import Image

CLIPS = ["bolt_fly", "bolt_muzzle", "bolt_impact", "hit_spark", "death_dust", "heal",
         "level_up", "rare_sparkle", "biome_wipe", "elite_warn", "boss_warn"]
CELL = 200
ground = Image.open(sys.argv[1]).convert("RGBA")
sheet = Image.new("RGBA", (CELL * 8, CELL * len(CLIPS)))
for y in range(0, sheet.height, ground.height):
    for x in range(0, sheet.width, ground.width):
        sheet.alpha_composite(ground, (x, y))
bad = 0
for r, clip in enumerate(CLIPS):
    for c, f in enumerate(sorted(glob.glob(f"art_src/vfx/anim/vfx_{clip}_[0-9][0-9].png"))):
        im = Image.open(f)
        a = np.asarray(im).astype(int)
        vis = a[..., 3] > 40
        mag = vis & (a[..., 0] > 180) & (a[..., 2] > 180) & (a[..., 1] < 120)
        bad += int(mag.sum())
        k = (CELL - 12) / max(im.size)
        im = im.resize((max(1, round(im.width * k)), max(1, round(im.height * k))), Image.LANCZOS)
        sheet.alpha_composite(im, (c * CELL + (CELL - im.width) // 2, r * CELL + (CELL - im.height) // 2))
sheet.convert("RGB").save(sys.argv[2])
print("magenta pixels:", bad)
