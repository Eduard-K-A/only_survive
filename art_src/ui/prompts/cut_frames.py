"""Cut the six UI frames from the raw sheet: key out magenta, keep the largest piece per cell."""
import sys
import numpy as np
from PIL import Image
from scipy import ndimage

SRC = "art_src/ui/raw/ui_frames_sheet_raw.png"
NAMES = [["ui_frame_panel", "ui_frame_card"], ["ui_btn_default", "ui_btn_pressed"], ["ui_btn_disabled", "ui_frame_bar"]]
img = np.array(Image.open(SRC).convert("RGBA")).astype(int)
r, g, b = img[..., 0], img[..., 1], img[..., 2]
magenta = (r > 180) & (b > 180) & (g < 110)
h, w = magenta.shape
for row in range(3):
    y0, y1 = row * h // 3, (row + 1) * h // 3
    solid = ~magenta[y0:y1]
    lab, n = ndimage.label(solid)
    sizes = ndimage.sum(solid, lab, range(1, n + 1))
    two = sorted((1 + int(i) for i in np.argsort(sizes)[-2:]), key=lambda k: np.where(lab == k)[1].min())
    for col, k in enumerate(two):
        mask = ndimage.binary_fill_holes(lab == k)
        ys, xs = np.where(mask)
        band = img[y0:y1].copy()
        band[..., 3] = np.where(mask, 255, 0)
        out = band[ys.min():ys.max() + 1, xs.min():xs.max() + 1].astype(np.uint8)
        name = NAMES[row][col]
        Image.fromarray(out).save(f"art_src/ui/cut/{name}.png")
        print(name, out.shape[1], "x", out.shape[0])

# Defringe: outline pixels still tinted by the magenta key become Ink Black.
import glob
for f in glob.glob("art_src/ui/cut/*.png"):
    a = np.array(Image.open(f)).astype(int)
    tint = (a[..., 3] > 0) & (a[..., 0] - a[..., 1] > 30) & (a[..., 2] - a[..., 1] > 30)
    a[tint, :3] = (23, 23, 25)
    Image.fromarray(a.astype(np.uint8)).save(f)
    print(f, "defringed", int(tint.sum()))

# Clear colour under transparent pixels, add a 4 px safety margin,
# and put the three button states on one shared canvas, centred.
def finish(path, size=None):
    im = Image.open(path)
    a = np.array(im)
    a[a[..., 3] == 0, :3] = 0
    im = Image.fromarray(a)
    w, h = size or im.size
    out = Image.new("RGBA", (w + 8, h + 8), (0, 0, 0, 0))
    out.paste(im, ((w + 8 - im.width) // 2, (h + 8 - im.height) // 2))
    out.save(path)
    print(path, out.size)

buttons = [f"art_src/ui/cut/ui_btn_{s}.png" for s in ("default", "pressed", "disabled")]
shared = (max(Image.open(p).width for p in buttons), max(Image.open(p).height for p in buttons))
for p in glob.glob("art_src/ui/cut/*.png"):
    finish(p, shared if p in buttons else None)
