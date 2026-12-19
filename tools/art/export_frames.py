"""Export approved animation frames at game size and write a Godot SpriteFrames resource.

All clips share one crop box (union of every frame's opaque area) so the character never jumps
between clips. Prints the pivot (pelvis) position inside the exported frame, for HeroData.

Usage: python3 -I tools/art/export_frames.py tools/art/rigs/hero.json art_src/hero/anim \
           assets/characters/hero resources/heroes/hero_frames.tres 256
(last argument: exported height in px of the reference image, i.e. the standing character;
 the pivot printed is the rig root joint, e.g. pelvis or center)
"""
import json
import os
import sys

import numpy as np
from PIL import Image

LOOPING = {"idle", "run", "hub_idle", "move", "charge"}
MARGIN = 4


def main(rig_path: str, src: str, out: str, tres: str, ref_h: int) -> None:
    rig = json.load(open(rig_path))
    name = rig["name"]
    pre = rig["anim"].get("prefix", "chr")
    names = rig["anim"].get("export_names", {})  # game clip names, e.g. enemies walk as "move"
    clips = rig["anim"]["clips"]
    frames = {c: [Image.open(os.path.join(src, f"{pre}_{name}_{c}_{i:02d}.png")) for i in range(s["frames"])]
              for c, s in clips.items()}
    boxes = [f.getbbox() for fs in frames.values() for f in fs if f.getbbox()]
    x0 = min(b[0] for b in boxes) - MARGIN
    y0 = min(b[1] for b in boxes) - MARGIN
    x1 = max(b[2] for b in boxes) + MARGIN
    y1 = max(b[3] for b in boxes) + MARGIN
    ref = Image.open(rig["reference"])
    k = ref_h / ref.height
    size = (round((x1 - x0) * k), round((y1 - y0) * k))
    pad = (next(iter(frames.values()))[0].width - ref.width) // 2  # animate_ref PAD
    px, py = rig["joints"][rig["anim"].get("root", "pelvis")]
    pivot = ((px + pad - x0) * k, (py + pad - y0) * k)
    os.makedirs(out, exist_ok=True)
    res_dir = "res://" + out.strip("/") + "/"
    ext, anims, n = [], [], 0
    for c, fs in frames.items():
        entries = []
        for i, f in enumerate(fs):
            fn = f"{pre}_{name}_{c}_{i:02d}.png"
            f.crop((x0, y0, x1, y1)).resize(size, Image.LANCZOS).save(os.path.join(out, fn))
            n += 1
            ext.append(f'[ext_resource type="Texture2D" path="{res_dir}{fn}" id="{n}"]')
            entries.append(f'{{"duration": 1.0, "texture": ExtResource("{n}")}}')
        anims.append('{"frames": [' + ", ".join(entries) + f'], "loop": {str(names.get(c, c) in LOOPING).lower()}, '
                     f'"name": &"{names.get(c, c)}", "speed": {float(clips[c]["fps"])}}}')
    with open(tres, "w") as fh:
        fh.write(f"[gd_resource type=\"SpriteFrames\" load_steps={n + 1} format=3]\n\n")
        fh.write("\n".join(ext) + "\n\n[resource]\nanimations = [" + ", ".join(anims) + "]\n")
    print("frame", size, "pivot", tuple(round(v, 1) for v in pivot))


if __name__ == "__main__":
    main(sys.argv[1], sys.argv[2], sys.argv[3], sys.argv[4], int(sys.argv[5]))
