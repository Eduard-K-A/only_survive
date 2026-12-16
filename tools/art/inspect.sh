#!/usr/bin/env bash
# Asset inspector on Codex (D-072, D-075, D-080).
# Usage: tools/art/inspect.sh "<brief: what was made, prompt used, reference path>" img1.png [img2.png ...]
# Prints the inspection; read-only sandbox, so Codex cannot change files.
set -euo pipefail
brief=$1; shift
args=()
for img in "$@"; do args+=(-i "$img"); done
{ cat "$(dirname "$0")/inspector.md"; printf '\n\n## This inspection\n%s\nImages attached: %s\n' "$brief" "$*"; } |
  codex exec -m gpt-6-sol -c model_reasoning_effort=low --skip-git-repo-check -s read-only "${args[@]}" -
