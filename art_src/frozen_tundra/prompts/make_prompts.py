"""Writes the Frozen Tundra kit prompts (8-part prompt rule, D-070)."""

from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW = "art_src/frozen_tundra/raw"
TAIL = "\n\nOnly generate and save the image. Do not run tests, lint, builds or any other command.\n"
STYLE = (
    "Style: Original 2D asset for a top-down mobile dark-fantasy survivor roguelite. Bold thick "
    "hand-inked near-black outer outline, thinner interior lines, slightly rough ink. Three-value "
    "grayscale cel shading, crosshatching only in deep shadows, frost-crusted weathered surfaces."
)
COLOUR = (
    "Colour: stone and ice in Stone Gray #85868A, Slate Gray #55565B and Dark Charcoal #303034 "
    "with a cold blue-gray tint; snow caps a pale cool gray, never pure white; old wood and iron "
    "in dark desaturated gray-brown. Ice Cyan #8AE5E8 only for tiny tips or thin cracks, never "
    "large bright crystal faces (cyan is reserved for XP gems). Shadows Ink Black #171719. No "
    "green, no orange, no warm brown."
)
MAGENTA = (
    "Constraints: plain flat pure magenta #FF00FF background filling the whole image, no magenta "
    "inside the subject, no text, letters, runes, heraldry or symbols, no logos, no characters, "
    "no statues of people."
)
PROPS = {
    "boulder": ("a_snowfield", "the snow-capped boulders at the right edge",
                "A cluster of two or three rounded gray boulders with thick snow caps and a few "
                "short icicles on the overhangs, small snow drift at the base."),
    "ice_cliff": ("a_snowfield", "the ice-cliff outcrop at the top left",
                  "A short jagged ice-crusted rock outcrop, two stepped ledges with snow on top and "
                  "icicles hanging from each ledge, loose rocks at its foot."),
    "dead_shrub": ("a_snowfield", "the dead frosted shrub at the right edge",
                   "A small leafless dead shrub with thin twisted frost-covered branches, a little "
                   "snow on its roots and a few stones."),
    "crystal": ("b_cavern", "the muted ice crystal cluster set in the cave wall",
                "A small cluster of five angular ice crystals growing out of a dark rock, the "
                "crystal faces desaturated Slate Gray with only tiny pale cyan tips, no glow."),
    "icicle_column": ("b_cavern", "the thick icicle column at the cave wall",
                      "A thick frozen column of fused icicles from floor to a broken top, pale "
                      "blue-gray ice with dark inked cracks, fallen ice chunks at its base."),
    "barrels": ("c_fortress", "the barrels at the right edge",
                "Two iron-banded wooden barrels, one upright and one fallen on its side, both "
                "crusted with snow and frost, a little snow drift around them."),
    "urn": ("c_fortress", "the toppled stone urn at the bottom left",
            "A large toppled stone brazier urn lying on its side, cracked rim, crusted with ice "
            "and short icicles, a few stone chunks around it, no fire."),
    "well": ("c_fortress", "the frozen well at the bottom right",
             "A round ruined stone well with a broken rim, the shaft filled with dark ice, snow "
             "on top of the stones and short icicles, loose stones around it."),
}
SIZE = {"boulder": 240, "ice_cliff": 300, "dead_shrub": 200, "crystal": 180,
        "icicle_column": 260, "barrels": 200, "urn": 240, "well": 260}


def write(name: str, text: str) -> None:
    (HERE / f"{name}.txt").write_text("$imagegen\n" + text.strip() + TAIL)


for key, (layout, where, subject) in PROPS.items():
    write(f"prop_{key}", f"""
Original 2D game prop for a top-down mobile dark-fantasy survivor roguelite: the {key.replace('_', ' ')} prop of the Frozen Tundra biome. It is placed at the edges of a portrait 1080x1920 arena and drawn in game about {SIZE[key]} px across; the hero is about 120 px tall.

References: Image 1 is the approved Frozen Tundra layout concept that shows this prop: {where}. Match that design. Image 2 is an approved Ruined Kingdom prop: match its line weight, cel shading, outline thickness and level of detail exactly, but not its subject or colour.

Subject: {subject}

View: three-quarter top-down view, same camera as the layout, the whole prop centred with nothing cropped, a soft contact shadow under its base.

{STYLE}

{COLOUR}

{MAGENTA} One prop only, no ground plane beyond a little snow at the base.

Output: save as a 1024x1024 PNG at {RAW}/bio_tundra_prop_{key}_raw.png""")

write("ground", f"""
Original 2D seamless ground texture for a top-down mobile dark-fantasy survivor roguelite: the arena floor of the Frozen Tundra biome. It tiles in both directions behind every fight on a portrait 1080x1920 screen, under 110 px dark enemies and a 120 px pale hero, so it must stay quiet and mid-dark.

References: Image 1 is the approved Snowfield layout concept; match its muted blue-gray packed snow floor in colour and texture. Image 2 is the approved Ruined Kingdom ground tile; match its low contrast, soft painted detail and how quiet it is, not its colour.

Subject: flat wind-packed snow and old ice seen straight from above, a few very faint soft wind streaks in random directions, a few faint hairline ice cracks, very slight mottling. Very low contrast; no props, no footprints, no shadows from objects, no strong directional pattern.

Style: hand-painted, lightly inked hairline cracks, soft and even, matching the hand-inked dark-fantasy look at low intensity.

Colour: muted blue-gray around #3C4049 to #464C56 as the base, slightly darker cracks, slightly lighter streaks. Values close together. Never bright white, no cyan, no green, no orange.

Constraints: seamless and tileable on all four edges, even lighting with no vignette, full-bleed, no text, letters, runes or symbols, no logos, no border.

Output: save as a 1024x1024 PNG at {RAW}/bio_tundra_ground_raw.png""")

write("ground_scatter", f"""
Original 2D ground-scatter decal sheet for a top-down mobile dark-fantasy survivor roguelite, Frozen Tundra biome. The pieces are laid flat on the snow floor at about 40 % opacity to break up the tiling; each piece is small (about 20 to 60 px in game) and must never look like a pickup.

References: Image 1 is the approved Snowfield layout concept; match its small stones and snow. Image 2 is the approved Ruined Kingdom ground-scatter decal; match its loose arrangement, flat look and line weight.

Subject: a loose spread of about fourteen small flat pieces seen from above: flat gray stone chips, small soft snow patches, two short thin ice cracks, a couple of broken ice flakes lying flat, one frozen twig. Pieces separated, spread evenly, nothing large, nothing shiny or gem-like.

Style: hand-inked, thin dark-gray outlines (not near-black), simple two-value shading, flat on the ground, no cast shadows.

Colour: Slate Gray #55565B and cool pale gray only, close in value. No cyan, no orange, no green.

{MAGENTA}

Output: save as a 1536x1024 PNG at {RAW}/bio_tundra_ground_scatter_raw.png""")

write("ground_ice", f"""
Original 2D ground decal for a top-down mobile dark-fantasy survivor roguelite, Frozen Tundra biome: a patch of frozen pond ice and a few flush old flagstones laid flat into the snow floor, used near the edges. In game about 420 px across at about 50 % opacity; it must not look like a hazard.

References: Image 1 is the approved Snowfield layout concept; match its quiet frozen pond at the lower left. Image 2 is the approved Ruined Kingdom flagstone decal; match its flat look and line weight.

Subject: an irregular flat patch of smooth dark ice with two or three faint cracks, its edge softly covered by snow, and a few worn flush flagstones half under the snow at one side. Seen straight from above, flat, no height, no glow.

Style: hand-inked, thin dark-gray outlines, simple two-value shading, flat, no cast shadows.

Colour: ice in dark blue-gray #343A44, stones in Slate Gray #55565B, snow edges a cool pale gray. Low contrast. No bright cyan, no orange, no green.

{MAGENTA}

Output: save as a 1024x1024 PNG at {RAW}/bio_tundra_ground_ice_raw.png""")

BORDER_COMMON = (
    "References: Image 1 is the approved Snowfield layout concept with this kind of edge framing; "
    "match its ice cliffs, snow-capped rocks and ink style exactly. Image 2 is the sheet of "
    "approved Frozen Tundra props; reuse their designs and line weight."
)
BORDER = {
    "top": ("horizontal", "the top edge", "fills the top 60 % of the image from left to right",
            "left and right ends", "bottom edge", "repeat horizontally", "1536x1024",
            "a high ice-crusted rock cliff running along the top with stepped snowy ledges and "
            "rows of hanging icicles, one muted crystal cluster and a dead frosted shrub, "
            "snow-capped boulders at its foot"),
    "top_b": ("horizontal", "the top edge (quieter alternate)", "fills the top 60 % of the image from left to right",
              "left and right ends", "bottom edge", "repeat horizontally", "1536x1024",
              "the same ice cliff but plain: just cliff, icicles and small snowy rocks at its "
              "foot, no crystals, no shrub, no landmark"),
    "side": ("vertical", "the left edge", "fills the left 60 % of the image from top to bottom",
             "top and bottom ends", "right edge", "repeat vertically", "1024x1536",
             "an ice cliff running down the left side with snowy ledges, icicles, one thick "
             "icicle column and snow-capped boulders at its foot"),
    "side_b": ("vertical", "the left edge (quieter alternate)", "fills the left 60 % of the image from top to bottom",
               "top and bottom ends", "right edge", "repeat vertically", "1024x1536",
               "the same ice cliff but plain: just cliff, icicles and small snowy rocks, no "
               "column, no landmark"),
    "bottom": ("horizontal", "the bottom edge", "fills the bottom 50 % of the image from left to right",
               "left and right ends", "top edge", "repeat horizontally", "1536x1024",
               "a low line of snow-capped boulders and ice chunks along the bottom with a fallen "
               "frozen log and a snow drift, lower than the top cliff"),
}
for key, (axis, edge, fill, ends, ragged, repeat, size, subject) in BORDER.items():
    write(f"border_{key}", f"""
Original 2D arena-border piece for a top-down mobile dark-fantasy survivor roguelite: {edge} strip of the Frozen Tundra biome. The arena is a large square of muted blue-gray snow; this border frames its edge so that reaching the edge looks like frozen cliffs instead of a hard stop. In game the border band is about 360 px deep on a portrait 1080x1920 screen; the hero is about 120 px tall.

{BORDER_COMMON}

Subject: A long {axis} band that {fill}: {subject}. Dense and solid along the image edge, ending in a ragged, irregular {ragged} with a few smaller pieces spilling onto the magenta. The {ends} must continue seamlessly so the strip can {repeat}: no object cut in half at those ends, the same depth at both ends.

View: three-quarter top-down view, the same camera as the layout concept.

{STYLE}

{COLOUR}

{MAGENTA}

Output: save as a {size} PNG at art_src/frozen_tundra/border/bio_tundra_border_{key}_raw.png""")
for key, where, subject in (
    ("corner_top", "top-left", "the corner where the top cliff meets the left cliff: a tall "
     "jagged ice-rock spire with snowy ledges and long icicles, cliffs leaving it to the right "
     "and downward, snowy boulders"),
    ("corner_bottom", "bottom-left", "the corner where the left cliff meets the low bottom rocks: "
     "a large snow-capped boulder pile with a broken frozen tree stump, the edges leaving it "
     "upward and to the right"),
):
    write(f"border_{key}", f"""
Original 2D arena-border corner piece for a top-down mobile dark-fantasy survivor roguelite: the {where} corner of the Frozen Tundra biome arena border. It joins the top or bottom strip and the left strip. In game about 640 px square on a portrait 1080x1920 screen; the hero is about 120 px tall.

{BORDER_COMMON}

Subject: {subject}. Solid in the {where} corner of the image, ragged towards the opposite corner, which stays magenta.

View: three-quarter top-down view, the same camera as the layout concept.

{STYLE}

{COLOUR}

{MAGENTA}

Output: save as a 1024x1024 PNG at art_src/frozen_tundra/border/bio_tundra_border_{key}_raw.png""")
