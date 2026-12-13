#!/usr/bin/env python3
"""Fail if player-facing text is hard-coded instead of using tr() keys (D-053).

Checks .tscn `text = "..."` values and .gd `.text = "..."` literals. A value counts as a key
when it is UPPER_SNAKE_CASE. Developer-only files are listed in ALLOWED.
"""
import pathlib
import re
import sys

ROOT = pathlib.Path(__file__).resolve().parent.parent
SCAN_DIRS = ["scenes", "scripts"]
ALLOWED = {"scripts/autoload/debug.gd"}
KEY = re.compile(r"^[A-Z0-9_]*$")
TSCN_TEXT = re.compile(r'^\s*text\s*=\s*"(.*)"\s*$')
GD_TEXT = re.compile(r'\.text\s*=\s*"([^"]*)"')


def main() -> int:
    problems = []
    for d in SCAN_DIRS:
        for path in sorted((ROOT / d).rglob("*")):
            rel = path.relative_to(ROOT).as_posix()
            if rel in ALLOWED or path.suffix not in (".tscn", ".gd"):
                continue
            pattern = TSCN_TEXT if path.suffix == ".tscn" else GD_TEXT
            for n, line in enumerate(path.read_text(encoding="utf-8").splitlines(), 1):
                m = pattern.search(line)
                if m and not KEY.match(m.group(1)):
                    problems.append(f"{rel}:{n}: hard-coded text \"{m.group(1)}\" (use a tr() key)")
    for p in problems:
        print(p)
    if problems:
        print(f"check_strings: {len(problems)} problem(s). Add keys to localization/strings.csv.")
        return 1
    print("check_strings: OK")
    return 0


if __name__ == "__main__":
    sys.exit(main())
