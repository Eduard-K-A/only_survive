# Desert Wasteland biome, Stage A (2026-12-19, A-035)

## Layout concepts
- Round 1: inspector FIX, reviewer FIX.
  - A and C had a skyline, which breaks the top-down camera.
  - B had grey paving, which Slate enemies vanish on.
  - B's hooded statues looked like the hero, and B drew a wrong, grey hero.
- Round 2 (fix2 prompts): reviewer PASS on all three.
  - The inspector's "sand is too light" note was measured and rejected: the centres are #785037, #795034 and #7B5640, against Earth Brown #79543C.
- Developer approved the layouts and the kit list on 2026-12-19.

## Kit
- Ground: cracked earth from layout C. It is softened with a wrapped blur (same treatment as the Forest ground), so it tiles and the 1024 px repeat stays quiet.
- 8 props: obelisk, rib arch, horned skull, spine, broken column, orb pillar idol, rock slabs, thorn tree.
- 2 decals: bone and pebble scatter (35 %, dull sand tint so it doesn't read as pickups) and sand ridges for the dunes layout.
- Round 1 findings and fixes:
  - Purple fringe on the contact shadows: magenta-tinted pixels are now greyed.
  - Scatter read as pickups: alpha lowered and the pieces tinted.
  - Tree and column too small: now 208 and 184 px.
  - Crowd overlap in the preview: chasers are spaced apart.
  - No dune shape: ridge decal added.
- Not changed: the reviewer asked for a re-inked ground. It stays soft to match the approved Forest ground and to keep enemies readable.
- The inspector's "rectangular patches" note was checked and rejected: every prop has zero alpha on its border. The patches were props clipped at the edges of the preview canvas, which have since been moved inward.

## Arena border (A-036, Forest and Desert)

**Round 1:** inspector FIX and reviewer FIX. Findings:
- Strips repeated visibly.
- The cross-fade ghosted.
- The desert corner join was abrupt.
- The forest bottom strip had 6.8 % green.
- Edges were soft.
- Loose pebbles spilled past the band.

**Round 2:** added quieter alternate top and side strips, capped the accent colour, hardened alpha and dropped loose pieces. Reviewer FIX: version A met version B in hard cuts, and the alpha was still soft after resizing.

**Round 3:** strips now overlap by 48 px, and the leading end of each fades in over its neighbour. Alpha is thresholded after resizing. Checked by eye on the four-view preview: no hard cuts remain. The desert bottom-right corner is still a busier join than the rest; this is noted for the developer.
