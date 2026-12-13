# Toolchain

Pin exact versions once installed. Do not upgrade mid-production.

| Tool | Purpose | Version | Status |
|---|---|---|---|
| Godot | Engine (Mobile renderer, typed GDScript) | 4.7.x — exact patch TBD | To verify on dev machine |
| Godot export templates | Android/iOS builds | must match Godot version | To verify |
| Krita | Concepts, sprites, frame animation, environments, VFX, store art | TBD | Installed |
| Figma | UI kit, icons, wireframes, palette/type styles | web | File: https://www.figma.com/design/HQE9LqTSW5MWAe69Km0LXK/only-you-survive |
| Git + Git LFS | Version control; LFS for .png .kra .wav .ogg | TBD | To verify |
| Android SDK (platform 36), ADB, scrcpy | Android builds and device testing | TBD | To verify |
| Xcode 26+ (Apple Silicon Mac) | iOS builds | TBD | To verify |
| GdUnit4 | Unit tests | TBD | Not installed |
| gdtoolkit (gdlint/gdformat) | Lint/format | TBD | Not installed |
| jsfxr / Audacity / LMMS | Audio | TBD | Not installed |

## Art pipeline

- Krita: draw at 2x in-game size, 6 px charcoal outline at 256 px source, export PNG RGBA sRGB per frame
  (`chr_hero_run_03.png`). Layered `.kra` sources go in `art_src/` (Git LFS).
- Figma: UI pieces exported as PNG at 1080-wide reference, 4 px outlines, 9-slice-ready. Keep palette
  (charcoal #2B2A2E, cream #F3E6C8, ...) and type as Figma styles.
- Godot: linear filtering, atlases max 2048x2048, `SpriteFrames` per character.
