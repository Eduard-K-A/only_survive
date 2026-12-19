# Ruined Kingdom layouts (2026-12-19)

Art plan step 8.2. Three layout concepts by Codex image_gen: A courtyard, B collapsed village, C royal graveyard.

**Round 1:** inspector FIX and reviewer FIX.
- A had grey paving that would hide grey enemies, and a flatter camera tilt than the others.
- C had a headless knight statue that could read as a character, and pale paving in the middle.
- All three had too much orange and bright torches, and some props reached into the middle.

**Round 2 (fix1 prompts):** A got dark earth, the tilt matches the Forest, and props moved out. C got a plinth with an urn instead of the statue and lost the middle paving. Each layout keeps one banner, and the torches are dim.

Reviewer: PASS. One optional note for the kit: give A a scatter of dark broken flagstones so it still reads as a courtyard.

## Kit and border (A-037)

**Round 1:** The inspector said FIX on two points, and both were rejected:
- The tank's green is part of its locked character design.
- The grey strip it flagged is the gap between two preview views.

Edge alpha was measured as clean: at most 2 magenta-tinted pixels per file.

The reviewer said FIX:
- Side wall blocks were about 1.6× bigger than the top wall's, with hard cuts at the joins.
- The rust stains on the stone read as orange.
- The dead tree was too warm.

**Round 2:** Codex redrew the side strips with matching block size and rubble at both ends. Rust is now muted on the strips in export_border.py, and the dead tree is muted in export_ruined.py. Reviewer: PASS.

Optional for later: a banner or shrub on side_b to break up the long stack of wall.
