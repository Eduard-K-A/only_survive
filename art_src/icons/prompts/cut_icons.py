"""Cut the upgrade icon sheet into art_src/icons/cut/ico_<kind>_<id>.png (256 px, 2x game size)
and build a preview on the UI panel colour at 128 px and 64 px.
Usage: python3 -I art_src/icons/prompts/cut_icons.py
"""
import numpy as np
from PIL import Image
from scipy.ndimage import binary_dilation, label

SHEET = "art_src/icons/raw/ico_upg_sheet_raw.png"
NAMES = [
    ["upg_vitality", "upg_armor", "upg_rapid_fire", "upg_magnet", "upg_regeneration"],
    ["upg_extra_projectile", "upg_sharp_edge", "upg_quick_feet", "upg_patch_up", None],
    ["perm_coin_gain", "perm_movement_speed", "perm_starting_damage", "perm_starting_health", "perm_xp_gain"],
]
SIDE = 256

im = Image.open(SHEET).convert("RGB")
a = np.asarray(im).astype(int)
r, g, b = a[..., 0], a[..., 1], a[..., 2]
bg = (r > 150) & (b > 150) & (g < 150)
bg |= binary_dilation(bg, iterations=3) & (np.minimum(r, b) - g > 60)
rgba = np.dstack([a, np.where(bg, 0, 255)]).astype(np.uint8)
rgba[bg, :3] = (23, 23, 25)
full = Image.fromarray(rgba, "RGBA")
cw, ch = im.width / 5, im.height / 3
cut = []
for row, names in enumerate(NAMES):
    for col, name in enumerate(names):
        if name is None:
            continue
        cell = full.crop((round(col * cw), round(row * ch), round((col + 1) * cw), round((row + 1) * ch)))
        # keep only the main piece (neighbouring frames can reach into the cell)
        alpha = np.asarray(cell)[..., 3] > 0
        lab, n = label(alpha)
        if n > 1:
            keep = 1 + int(np.argmax(np.bincount(lab.ravel())[1:]))
            arr = np.asarray(cell).copy()
            arr[lab != keep, 3] = 0
            cell = Image.fromarray(arr, "RGBA")
        part = cell.crop(cell.getbbox())
        k = (SIDE - 8) / max(part.size)
        part = part.resize((round(part.width * k), round(part.height * k)), Image.LANCZOS)
        out = Image.new("RGBA", (SIDE, SIDE), (23, 23, 25, 0))
        out.alpha_composite(part, ((SIDE - part.width) // 2, (SIDE - part.height) // 2))
        out.save(f"art_src/icons/cut/ico_{name}.png")
        cut.append(out)
prev = Image.new("RGBA", (7 * 140 + 20, 2 * 150 + 2 * 80 + 20), (23, 23, 25, 255))
for i, ic in enumerate(cut):
    prev.alpha_composite(ic.resize((128, 128), Image.LANCZOS), (10 + (i % 7) * 140, 10 + (i // 7) * 150))
    prev.alpha_composite(ic.resize((64, 64), Image.LANCZOS), (10 + (i % 7) * 140 + 32, 320 + (i // 7) * 80))
prev.convert("RGB").save("art_src/icons/ico_upg_preview.png")
print(len(cut), "icons")
