"""Render a character stickman (D-074) and its overlay on the reference.

Usage: python3 -I tools/art/stickman.py tools/art/rigs/<name>.json <out_dir>
Writes <name>_stickman.png (plain) and <name>_stickman_overlay.png (on the reference).
"""
import json
import os
import sys

from PIL import Image, ImageDraw

BG = (44, 51, 43, 255)
BONE = (245, 240, 229, 255)
JOINT = (242, 139, 53, 255)


def draw(rig: dict, base: Image.Image) -> Image.Image:
    img = base.copy()
    d = ImageDraw.Draw(img)
    j = rig["joints"]
    for a, b in rig["bones"]:
        d.line([tuple(j[a]), tuple(j[b])], fill=BONE, width=6)
    for name, (x, y) in j.items():
        d.ellipse([x - 8, y - 8, x + 8, y + 8], fill=JOINT, outline=(23, 23, 25, 255), width=2)
        d.text((x + 10, y - 6), name, fill=BONE)
    return img


def main(rig_path: str, out_dir: str) -> None:
    rig = json.load(open(rig_path))
    ref = Image.open(rig["reference"]).convert("RGBA")
    plain = Image.new("RGBA", ref.size, BG)
    over = Image.new("RGBA", ref.size, BG)
    faded = ref.copy()
    faded.putalpha(faded.getchannel("A").point(lambda a: a * 45 // 100))
    over.alpha_composite(faded)
    os.makedirs(out_dir, exist_ok=True)
    draw(rig, plain).save(os.path.join(out_dir, f"{rig['name']}_stickman.png"))
    draw(rig, over).save(os.path.join(out_dir, f"{rig['name']}_stickman_overlay.png"))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2])
