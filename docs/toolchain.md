# Toolchain

Pin exact versions once installed. Do not upgrade mid-production.

| Tool | Purpose | Version | Status |
|---|---|---|---|
| Godot | Engine (Mobile renderer, typed GDScript) | 4.8.stable.official.6b1d9928d | Installed (Homebrew cask, /Applications/Godot.app) |
| Godot export templates | Android/iOS builds | 4.8.stable (must match Godot exactly) | Installed (Android, iOS) |
| Krita | Concepts, sprites, frame animation, environments, VFX, store art | TBD (check Help → About) | Installed |
| Figma | UI kit, icons, wireframes, palette/type styles | web | File: https://www.figma.com/design/HQE9LqTSW5MWAe69Km0LXK/only-you-survive |
| Git + Git LFS | Version control; LFS for .png .kra .wav .ogg | git-lfs 3.8.1 | Installed, `git lfs install` done |
| Android SDK (platform 36), ADB, scrcpy | Android builds and device testing | adb 37.0.1, platform 36, build-tools 36.1.0 (Godot 4.8 requires this exact version), cmdline-tools latest (~/Library/Android/sdk) | Installed |
| Java (JDK) | Android Gradle builds | Zulu 17 (/Library/Java/JavaVirtualMachines/zulu-17.jdk) | Installed; set in Godot Editor Settings → Export → Android |
| Xcode 26+ (Apple Silicon Mac) | iOS builds | Xcode 27.1 (27A9275) | Installed |
| GdUnit4 | Unit tests (`addons/gdUnit4`, MIT) | 6.2.3 | Installed; verified on Godot 4.8 (officially lists ≤ 4.7.1). CLI needs `--ignoreHeadlessMode` |
| gdtoolkit (gdlint/gdformat) | Lint/format (`gdlintrc`) | 4.5.0 | Install: `pip install "gdtoolkit==4.5.0"` |
| jsfxr / Audacity / LMMS | Audio | TBD | Not installed |

## Art pipeline

- Krita: draw at 2x in-game size, 6 px charcoal outline at 256 px source, export PNG RGBA sRGB per frame
  (`chr_hero_run_03.png`). Layered `.kra` sources go in `art_src/` (Git LFS).
- Figma: UI pieces exported as PNG at 1080-wide reference, 4 px outlines, 9-slice-ready. Keep palette
  (charcoal #2B2A2E, cream #F3E6C8, ...) and type as Figma styles.
- Godot: linear filtering, atlases max 2048x2048, `SpriteFrames` per character.

## Dev machine

Apple Silicon Mac (arm64), macOS (Darwin 27). Homebrew.

**Do not run `brew upgrade` on the `godot` cask** — it would move the pinned engine version. Upgrade only as a deliberate, documented decision.

## Live testing on the Android emulator
1. Start the emulator: `~/Library/Android/sdk/emulator/emulator -avd Pixel_10a &`, check `adb devices`.
2. Godot editor, Debug menu: tick Deploy with Remote Debug, Synchronize Scene Changes and
   Synchronize Script Changes. Leave **Small Deploy with Network File System off**: with it on,
   ResourceLoader.list_directory returns nothing, so the game loads no enemies, upgrades or gear.
3. Remote Deploy button (right of Stop) → the emulator, or Shift+Cmd+B. Untick "Mirror Android
   devices" unless scrcpy is installed (`brew install scrcpy`).
4. Saved scripts and scenes update the running game; `.tres` data or images need a redeploy.
