"""Stickman pose guides for the Boss stepping clips (D-074), attached to each Codex redraw.

Usage: python3 -I tools/art/boss_guides.py <out_dir>
Writes guide_<clip>_NN.png (1024x1024): three-quarter view facing screen-right, floor at y 990.
Near leg/arm (gauntlet side) light, far leg/arm (claw + chain side) dark. The pelvis x stays fixed
so the torso is registered; only its height changes (drop on each footfall).
"""
import math
import os
import sys

from PIL import Image, ImageDraw

BG = (44, 51, 43)
NEAR = (245, 240, 229)
FAR = (120, 120, 126)
TORSO = (200, 200, 200)
JOINT = (242, 139, 53)
FLOOR = 990
THIGH, SHIN = 105, 118


def knee(hip: tuple, foot: tuple) -> tuple:
    """Two-bone IK, knee bending forward (+x)."""
    dx, dy = foot[0] - hip[0], foot[1] - hip[1]
    d = min(math.hypot(dx, dy), THIGH + SHIN - 1)
    a = math.atan2(dy, dx)
    k = math.acos((THIGH ** 2 + d ** 2 - SHIN ** 2) / (2 * THIGH * d))
    opts = [(hip[0] + THIGH * math.cos(a + s * k), hip[1] + THIGH * math.sin(a + s * k)) for s in (-1, 1)]
    return max(opts, key=lambda p: p[0])


# per frame: pelvis y, near foot, far foot, lean (deg, + = forward), arm swing (+ = near arm forward)
WALK = [  # heavy, slow giant: short lift, deep sink on each footfall, forward slump
    (780, (590, 990), (430, 986), 8, -0.6),   # contact, near leg forward, heel lands
    (818, (560, 990), (415, 975), 11, -0.3),  # down: deep knee bend, whole body sinks
    (782, (515, 990), (520, 960), 8, 0),      # passing: far foot just clears the floor
    (780, (430, 986), (590, 990), 8, 0.6),    # contact, far leg forward
    (818, (415, 975), (560, 990), 11, 0.3),   # down
    (782, (520, 960), (515, 990), 8, 0),      # passing: near foot just clears the floor
]
CHARGE = [
    (800, (690, 990), (350, 945), 22, -1),
    (778, (525, 990), (565, 895), 24, 0),
    (800, (350, 945), (690, 990), 22, 1),
    (778, (565, 895), (525, 990), 24, 0),
]


def draw(pel_y: float, near: tuple, far: tuple, lean: float, swing: float) -> Image.Image:
    img = Image.new("RGB", (1024, 1024), BG)
    d = ImageDraw.Draw(img)
    d.line([(0, FLOOR), (1024, FLOOR)], fill=(90, 98, 88), width=3)
    px = 512
    r = math.radians(lean)
    neck = (px + 330 * math.sin(r), pel_y - 330 * math.cos(r))
    head = (neck[0] + 60 * math.sin(r) + 20, neck[1] - 110)
    hip_n, hip_f = (px + 12, pel_y), (px - 12, pel_y)
    sh_n, sh_f = (neck[0] + 40, neck[1] + 40), (neck[0] - 40, neck[1] + 30)
    hand_n = (sh_n[0] + 90 * swing + 10, sh_n[1] + 200)
    hand_f = (sh_f[0] - 70 * swing - 60, sh_f[1] + 230)
    chain_end = (hand_f[0] - 150, FLOOR - 4)
    # far side first
    for a, b in [(hip_f, knee(hip_f, far)), (knee(hip_f, far), far), (sh_f, hand_f)]:
        d.line([a, b], fill=FAR, width=14)
    d.line([hand_f, chain_end], fill=FAR, width=6)
    d.line([(px, pel_y), neck], fill=TORSO, width=26)
    d.ellipse([head[0] - 95, head[1] - 95, head[0] + 95, head[1] + 95], outline=TORSO, width=10)
    d.polygon([(head[0] + 95, head[1] + 10), (head[0] + 60, head[1] + 40), (head[0] + 105, head[1] + 45)], fill=TORSO)
    for a, b in [(hip_n, knee(hip_n, near)), (knee(hip_n, near), near), (sh_n, hand_n)]:
        d.line([a, b], fill=NEAR, width=18)
    for p in [hip_n, knee(hip_n, near), near, hip_f, knee(hip_f, far), far, neck, hand_n, hand_f]:
        d.ellipse([p[0] - 9, p[1] - 9, p[0] + 9, p[1] + 9], fill=JOINT)
    return img


def main(out: str) -> None:
    os.makedirs(out, exist_ok=True)
    for clip, frames in (("walk", WALK), ("charge", CHARGE)):
        for i, f in enumerate(frames):
            draw(*f).save(os.path.join(out, f"guide_{clip}_{i:02d}.png"))


if __name__ == "__main__":
    main(sys.argv[1])
