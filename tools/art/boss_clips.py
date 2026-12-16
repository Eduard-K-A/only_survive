"""Write the Boss clip table (frames, fps, redraw entries) into tools/art/rigs/boss.json.

Usage: python3 -I tools/art/boss_clips.py
Every frame is a Codex redraw art_src/boss/redraw/<clip>_NN_raw.png. Registration (anchor x, see
fit_redraw.fit): the chest core centre, so the torso stays put and only the legs and arms move.
Death uses its first frame's core x for every frame (one camera), so the topple travels.
"""
import json
import os

import numpy as np
from PIL import Image

RIG = "tools/art/rigs/boss.json"
CLIPS = {"idle": (4, 6), "walk": (6, 8), "telegraph_slam": (4, 7), "slam": (4, 12),
         "telegraph_charge": (3, 7), "charge": (4, 12), "phase_change": (6, 8), "hit": (2, 12),
         "death": (7, 10)}
FIXED_CAMERA = {"death"}
SCALE = 1.0  # redraws are drawn at the reference's scale (1024 canvas)


def core_x(path: str) -> float | None:
    """x centre of the chest core: the largest saturated-red mass (the eyes are small)."""
    from scipy.ndimage import label
    a = np.asarray(Image.open(path).convert("RGB")).astype(int)
    r, g, b = a[:, :, 0], a[:, :, 1], a[:, :, 2]
    lab, n = label((r - np.maximum(g, b) > 90) & (b < 140))
    if not n:
        return None
    sizes = np.bincount(lab.ravel())
    sizes[0] = 0
    if sizes.max() < 1500:  # core dark or hidden
        return None
    return round(float(np.nonzero(lab == sizes.argmax())[1].mean()), 1)


def main() -> None:
    rig = json.load(open(RIG))
    clips = {}
    for clip, (n, fps) in CLIPS.items():
        red = {}
        first = None
        for i in range(n):
            raw = f"art_src/boss/redraw/{clip}_{i:02d}_raw.png"
            if not os.path.exists(raw):
                continue
            x = core_x(raw)
            first = first if first is not None else x
            if clip in FIXED_CAMERA or x is None:
                x = first
            red[str(i)] = [raw, SCALE, 0] + ([x] if x is not None else [])
        clips[clip] = {"frames": n, "fps": fps, "redraw": red}
    rig["anim"]["clips"] = clips
    json.dump(rig, open(RIG, "w"), indent=2)
    open(RIG, "a").write("\n")
    for c, v in clips.items():
        print(c, {k: (e[3] if len(e) > 3 else None) for k, e in v["redraw"].items()})


if __name__ == "__main__":
    main()
