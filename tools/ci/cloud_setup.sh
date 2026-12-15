#!/usr/bin/env bash
# Setup script for the cloud environment: Godot 4.8 (headless, Linux) + gdtoolkit,
# so `make lint`, `make test` and `make smoke` run in cloud sessions. Idempotent.
set -euo pipefail
GODOT_VERSION="4.8-stable"
DEST="$HOME/.local/bin"
mkdir -p "$DEST"
if ! command -v godot >/dev/null 2>&1; then
  tmp="$(mktemp -d)"
  curl -fsSL -o "$tmp/godot.zip" \
    "https://github.com/godotengine/godot-builds/releases/download/${GODOT_VERSION}/Godot_v${GODOT_VERSION}_linux.x86_64.zip"
  unzip -q "$tmp/godot.zip" -d "$tmp"
  install -m 755 "$tmp/Godot_v${GODOT_VERSION}_linux.x86_64" "$DEST/godot"
  rm -rf "$tmp"
fi
pip install --quiet "gdtoolkit==4.5.0"
export PATH="$DEST:$PATH"
godot --version
# PNG/art are Git LFS objects; without them every texture is a pointer and imports as invalid.
git lfs install --local >/dev/null
git lfs pull
godot --headless --path . --import >/dev/null 2>&1 || true  # first import builds .godot/ for tests
