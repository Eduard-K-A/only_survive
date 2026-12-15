"""Build the reference-set review sheet: cast at in-game scale on the arena ground, 64 px
silhouettes, and the silhouette-overlap check (plan §6).

Usage: python3 -I tools/art/reference_sheet.py <out.png>
"""
import sys
from itertools import combinations

import numpy as np
from PIL import Image, ImageDraw, ImageFont

REF = "art_src/reference/ref_{}.png"
# On-screen height in px at 1080 wide (bible §4b: Elite 1.4x Chaser; hero the focal size).
CAST = [("hero", 120), ("speedster", 80), ("chaser", 110), ("runner", 115),
        ("tank", 170), ("elite", 154), ("boss", 300)]
GROUND = (44, 51, 43)
BG = (23, 23, 25)
TEXT = (245, 240, 229)
MUTED = (182, 181, 177)
FONT = "/System/Library/Fonts/Supplemental/Arial Rounded Bold.ttf"
SIL = 64
SCALE = 1.45  # sheet scale relative to in-game size
MAX_IOU = 0.70


def font(size: int) -> ImageFont.FreeTypeFont:
    return ImageFont.truetype(FONT, size)


def scaled(img: Image.Image, height: int) -> Image.Image:
    return img.resize((max(1, round(img.width * height / img.height)), height), Image.LANCZOS)


def silhouette_mask(img: Image.Image) -> np.ndarray:
    s = img.copy()
    s.thumbnail((SIL, SIL), Image.LANCZOS)
    canvas = Image.new("L", (SIL, SIL), 0)
    canvas.paste(s.getchannel("A"), ((SIL - s.width) // 2, SIL - s.height))
    return np.asarray(canvas) > 127


def main(out: str) -> None:
    imgs = {n: Image.open(REF.format(n)).convert("RGBA") for n, _ in CAST}
    W, H = 1800, 1180
    sheet = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((40, 28), "ONLY SURVIVE  —  Reference set v2", font=font(40), fill=TEXT)
    d.text((40, 80), "Locked designs (art bible §4b). Top: in-game scale x1.45 on the Haunted Forest ground. "
           "Bottom: 64 px silhouettes.", font=font(20), fill=MUTED)
    # cast at 2x in-game scale on ground
    ground = Image.new("RGB", (W - 80, 700), GROUND)
    gd = ImageDraw.Draw(ground)
    x, base = 30, 640
    for name, h in CAST:
        im = scaled(imgs[name], round(h * SCALE))
        gd.ellipse([x + im.width * 0.15, base - 14, x + im.width * 0.85, base + 14], fill=(30, 34, 29))
        ground.paste(im, (int(x), base - im.height + 6), im)
        gd.text((x + im.width / 2, base + 22), name.capitalize(), font=font(22), fill=TEXT, anchor="ma")
        x += im.width + 18
    sheet.paste(ground, (40, 120))
    # silhouettes
    y0 = 850
    d.text((40, y0), "Silhouettes at 64 px", font=font(26), fill=TEXT)
    masks = {}
    for i, (name, _) in enumerate(CAST):
        m = silhouette_mask(imgs[name])
        masks[name] = m
        tile = Image.fromarray(np.where(m, 0, 230).astype(np.uint8), "L").convert("RGB")
        sheet.paste(tile.resize((128, 128), Image.NEAREST), (40 + i * 150, y0 + 44))
        d.text((40 + i * 150 + 64, y0 + 178), name, font=font(18), fill=MUTED, anchor="ma")
    # overlap check
    worst = []
    for a, b in combinations([n for n, _ in CAST], 2):
        inter = np.logical_and(masks[a], masks[b]).sum()
        union = np.logical_or(masks[a], masks[b]).sum()
        worst.append((inter / union, a, b))
    worst.sort(reverse=True)
    x0 = 1120
    d.text((x0, y0), "Silhouette overlap (IoU, max 0.70)", font=font(22), fill=TEXT)
    for i, (iou, a, b) in enumerate(worst[:5]):
        ok = iou < MAX_IOU
        d.text((x0, y0 + 40 + i * 30), f"{a} / {b}: {iou:.2f} {'ok' if ok else 'TOO SIMILAR'}",
               font=font(20), fill=MUTED if ok else (217, 67, 67))
    sheet.save(out)
    print("worst pairs:", [(round(i, 2), a, b) for i, a, b in worst[:5]])


if __name__ == "__main__":
    main(sys.argv[1])
