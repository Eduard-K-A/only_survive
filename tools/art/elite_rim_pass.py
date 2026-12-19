"""Post-pass for the Elite's redrawn attack frames 00-02 (run after animate_ref.py).

The image-model redraws lack the violet inner rim the rig frames have; this tints a
thin band just inside the outline violet and darkens the frame one value step so
the strike matches telegraph_03 and attack_03. Rebuilds the attack sheet and GIF.
"""
import numpy as np
from PIL import Image
from scipy.ndimage import binary_erosion

ANIM = "art_src/elite/anim/enm_elite_attack_0%d.png"
RIM = np.array([120, 60, 200])
RIM_MIX = 0.45
DARKEN = 0.92
BAND_PX = 10
OUTLINE_PX = 4

for i in range(3):
    a = np.asarray(Image.open(ANIM % i).convert("RGBA")).astype(float)
    solid = a[..., 3] > 128
    band = solid & ~binary_erosion(solid, iterations=BAND_PX) & binary_erosion(solid, iterations=OUTLINE_PX)
    rgb = a[..., :3] * DARKEN
    sel = band & (a[..., :3].mean(-1) >= 45)
    rgb[sel] = rgb[sel] * (1 - RIM_MIX) + RIM * RIM_MIX
    a[..., :3] = rgb
    Image.fromarray(a.clip(0, 255).astype("uint8")).save(ANIM % i)

# attack_03 is a rig frame and already has its rim: only match the value
a = np.asarray(Image.open(ANIM % 3).convert("RGBA")).astype(float)
a[..., :3] *= DARKEN
Image.fromarray(a.clip(0, 255).astype("uint8")).save(ANIM % 3)

frames = [Image.open(ANIM % i).convert("RGBA") for i in range(4)]
w, h = frames[0].size
sheet = Image.new("RGBA", (w * 4, h), (0, 0, 0, 0))
for i, f in enumerate(frames):
    sheet.alpha_composite(f, (i * w, 0))
sheet.save("art_src/elite/anim/enm_elite_attack_sheet.png")
gif = []
for f in frames:
    bg = Image.new("RGBA", f.size, (90, 85, 80, 255))
    bg.alpha_composite(f)
    gif.append(bg.convert("RGB").resize((int(w * 0.35), int(h * 0.35))))
gif[0].save("art_src/elite/anim/enm_elite_attack_preview.gif", save_all=True, append_images=gif[1:], duration=83, loop=0)
