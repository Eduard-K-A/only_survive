# Art and agent rules (one place to look)

Summary of every locked rule for making art. The decision log (docs/decisions.md) is the source;
the plan (docs/plans/P1-art-and-animation.md) has the details. If they disagree, decisions.md wins.

## Style
- **Style = docs/art_bible.md** (D-066): hand-inked chibi dark fantasy, grayscale plus meaningful
  accents. Warm orange = the player; Boss core is harsher red-orange; XP is the only blue (D-068).
- **Locked designs and canonical references:** bible §4b; images in `art_src/reference/` (D-068).
- Original work only: never prompt with or trace other games' assets or names (D-003, D-066).

## Who makes the art
- **AI image agents make the art, Claude orchestrates** (D-064): Claude writes briefs, runs the
  agents, post-processes, checks and logs.
- **Tool: Codex only** (D-081, replaces the tool split of D-068/D-071):
  - **Codex built-in image_gen** makes every image: characters, bosses, enemies, references,
    animation poses and frames, props, tiles, icons, backgrounds, UI images. Attach the
    reference (and the previous frame for animation) with `-i`.
  - **Animation:** every new pose or frame is drawn by Codex. The rig (`tools/art/animate_ref.py`)
    only registers, fits and assembles Codex frames (rig `redraw` entries); rig deformation
    alone is not an animation. Walks are real stepping cycles (contact, down, passing per leg)
    with the torso registered so the figure does not drift.
  - Figma `generate_image` and other image tools are not used for art.
  - Commands and settings: docs/agent_usage.md §4.
- **Storage:** Codex saves straight to `art_src/` (git + LFS). Figma only gets review sheets and
  images the UI needs. Krita is for small fixes, part separation and value grading.

## Art first, code later (D-065)
- Art work touches only `tools/art/`, `art_src/`, `assets/`, `docs/` and Figma.
- A set goes into the game only after the developer writes "approved: <set>" in chat.

## Writing image requests (D-070)
Every request is descriptive, detailed and accurate, in 8 parts:
1. purpose and in-game size
2. references (which image is which and what must match)
3. subject in full detail, including counts and which hand holds what
4. pose and view
5. the fixed style block
6. colours with bible HEX values
7. constraints (white background, one subject, no text, no glow)
8. output path

Facts come only from the bible, the plan or approved references. Every fix round repeats the
details that stay the same. Every Codex request ends with "Only generate and save the image. Do
not run tests, lint, builds or any other command."

## Building humanoid characters (D-074, D-073)
1. **Stickman first:** Claude builds the stickman in `tools/art/rigs/<name>.json` (joints, bone
   lengths, part pivots, draw order, base pose measured from the reference). It is rendered with
   `tools/art/stickman.py` and overlaid on the reference.
2. The asset inspector checks the stickman's proportions and joints before any part is made.
3. **Parts are generated and fitted to the stickman** with `tools/art/fit_parts.py`. Each part is
   scaled to its bone, pinned at its joint, rotated to the bone angle and coloured per the bible.
   Joints that bend (shoulder, elbow, hip, knee) get separate parts.
4. **Misaligned parts are redrawn, not forced** (D-073): if a part does not sit right within its
   natural joint range, Codex redraws that one part at the correct angle, proportions and
   placement, with the reference and the current assembly attached. Then reassemble and inspect.
5. The same stickman drives every animation pose.

## Checks (D-072, D-065)
- **asset inspector** (UI/UX + 2D design), run on Codex with `tools/art/inspect.sh` (D-080; prompt
  in `tools/art/inspector.md`): after every generation and every assembly step. It
  checks the right character, part placement, design details, readability, cutout and AI faults.
  FIX items are fixed before the next step. For animations it checks every frame at full and
  in-game size: motion principles, timing, loops, registration, and seams revealed by motion.
- **Comprehensive critique** (D-075): every inspection and review lists each issue with the
  problem (where, why it matters), an exact fix with numbers, a workaround if the fix is not
  possible, and optional improvements toward shipped-game quality. It also says what it could
  not check.
- **art-reviewer** (senior game dev / 2D designer / animator): reviews each finished set before the
  developer sees it, with at most 3 fix rounds. Reports go in docs/art_reviews/.
- Automatic checks (plan §6): palette, 64 px silhouette, value, accent budget, technical, crowd
  preview.
- Every asset is logged in docs/asset_ledger.md with its tool and model.

## Agents and tokens (D-069)
- The main session is locked to **Opus 5.5, low effort**.
- Other agents are used only when the scope needs them, with the cheapest model that does the job
  (table in docs/agent_usage.md). Finished agents are reused instead of starting new ones.
- Figma credits and Codex quota: regenerate only what failed.

## Figma
- Use only the only-you-survive file (fileKey HQE9LqTSW5MWAe69Km0LXK). Never create new files.
