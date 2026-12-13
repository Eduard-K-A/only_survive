#!/usr/bin/env python3
"""Asset lint (BP-51, D-058).

Default: every file in assets/ follows the naming rule.
--release: additionally fail if any scene, resource or script references a placeholder (_ph).
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
ASSETS = ROOT / "assets"
PREFIXES = "chr|enm|pck|ico|ui|bio|vfx|sfx|mus|fnt"
NAME = re.compile(rf"^({PREFIXES})_[a-z0-9]+(_[a-z0-9]+)*\.(png|ogg|wav|ttf|otf)$")
IGNORED_SUFFIXES = {".import", ".uid"}
IGNORED_NAMES = {".gitkeep", "LICENSE", "LICENSE.txt", "OFL.txt"}
PLACEHOLDER = re.compile(r'res://[^"\s]*_ph\.[a-z0-9]+')
REFERENCE_DIRS = ["scenes", "resources", "scripts"]


def check_names() -> list[str]:
    problems = []
    for path in sorted(ASSETS.rglob("*")):
        if path.is_dir() or path.name in IGNORED_NAMES or path.suffix in IGNORED_SUFFIXES:
            continue
        if not NAME.match(path.name):
            rel = path.relative_to(ROOT).as_posix()
            problems.append(f"{rel}: name must match <{PREFIXES}>_lower_snake.(png|ogg|wav|ttf|otf)")
    return problems


def check_placeholders() -> list[str]:
    problems = []
    for d in REFERENCE_DIRS:
        for path in sorted((ROOT / d).rglob("*")):
            if path.suffix not in (".tscn", ".tres", ".gd"):
                continue
            for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                for ref in PLACEHOLDER.findall(line):
                    problems.append(f"{path.relative_to(ROOT).as_posix()}:{n}: placeholder {ref}")
    return problems


def main() -> int:
    problems = check_names()
    if "--release" in sys.argv:
        problems += check_placeholders()
    for p in problems:
        print(p)
    if problems:
        print(f"check_assets: {len(problems)} problem(s).")
        return 1
    print("check_assets: OK" + (" (release)" if "--release" in sys.argv else ""))
    return 0


if __name__ == "__main__":
    sys.exit(main())
