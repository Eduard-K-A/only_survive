"""Writes the Ruined Kingdom kit prompts (8-part prompt rule, D-070)."""

from pathlib import Path

HERE = Path(__file__).resolve().parent
RAW = "art_src/ruined_kingdom/raw"
TAIL = "\n\nOnly generate and save the image. Do not run tests, lint, builds or any other command.\n"
STYLE = (
    "Style: Original 2D asset for a top-down mobile dark-fantasy survivor roguelite. Bold thick "
    "hand-inked near-black outer outline, thinner interior lines, slightly rough ink. Three-value "
    "grayscale cel shading, crosshatching only in deep shadows, chipped and weathered surfaces."
)
COLOUR = (
    "Colour: stone in Stone Gray #85868A, Slate Gray #55565B and Dark Charcoal #303034; old wood "
    "and earth in muted Earth Brown #79543C; muted orange #C2733A only for one small detail if "
    "any (a faded cloth scrap or a dim ember). Shadows Ink Black #171719. No green, no blue."
)
MAGENTA = (
    "Constraints: plain flat pure magenta #FF00FF background filling the whole image, no magenta "
    "inside the subject, no text, letters, runes, heraldry or symbols, no logos, no characters, "
    "no statues of people."
)
PROPS = {
    "wall": ("a_courtyard", "the broken crenellated wall segment at the top left",
             "A short ruined stretch of castle wall with three crenellations, one missing, a crack "
             "down the middle, fallen blocks piled at its foot."),
    "tower": ("a_courtyard", "the round broken tower stump at the bottom left",
              "The hollow stump of a round stone tower, broken off unevenly at about two storeys, "
              "a dark empty interior, loose blocks around the base."),
    "fountain": ("a_courtyard", "the dry fountain at the bottom right",
                 "A dry round stone fountain basin with a broken central pillar and cracked rim, "
                 "a little dirt inside, no water."),
    "cottage": ("b_village", "the roofless stone cottage at the top left",
                "A small roofless stone cottage with an arched doorway, a few charred roof beams "
                "and broken clay tiles left on top, one window, rubble at its foot."),
    "well": ("b_village", "the stone well at the top right",
             "A round stone village well with a wooden frame, a crank and a frayed rope, a few "
             "loose stones around it."),
    "mausoleum": ("c_graveyard", "the small crypt at the top right",
                  "A small square stone crypt with two columns, a dark open doorway, short steps "
                  "and a cracked roof, one faded cloth scrap hanging by the door."),
    "tombs": ("c_graveyard", "the tilted headstones",
              "A small group of three plain tilted headstones of different heights and one broken "
              "stump, on a low mound of dry earth with a few dead leaves."),
    "dead_tree": ("c_graveyard", "the leafless dead tree at the bottom right",
                  "A gnarled leafless dead tree with twisted branches and roots gripping a few "
                  "stones, no leaves."),
}
SIZE = {"wall": 300, "tower": 280, "fountain": 240, "cottage": 300, "well": 220,
        "mausoleum": 300, "tombs": 220, "dead_tree": 280}


def write(name: str, text: str) -> None:
    (HERE / f"{name}.txt").write_text("$imagegen\n" + text.strip() + TAIL)


for key, (layout, where, subject) in PROPS.items():
    write(f"prop_{key}", f"""
Original 2D game prop for a top-down mobile dark-fantasy survivor roguelite: the {key.replace('_', ' ')} prop of the Ruined Kingdom biome. It is placed at the edges of a portrait 1080x1920 arena and drawn in game about {SIZE[key]} px across; the hero is about 120 px tall.

References: Image 1 is the approved Ruined Kingdom layout concept that shows this prop: {where}. Match that design. Image 2 is an approved Desert Wasteland prop: match its line weight, cel shading, outline thickness and level of detail exactly, but not its subject.

Subject: {subject}

View: three-quarter top-down view, same camera as the layout, the whole prop centred with nothing cropped, a soft contact shadow under its base.

{STYLE}

{COLOUR}

{MAGENTA} One prop only, no ground plane beyond a little dirt at the base.

Output: save as a 1024x1024 PNG at {RAW}/bio_ruined_prop_{key}_raw.png""")

write("ground", f"""
Original 2D seamless ground texture for a top-down mobile dark-fantasy survivor roguelite: the arena floor of the Ruined Kingdom biome. It tiles in both directions behind every fight on a portrait 1080x1920 screen, under 110 px dark enemies and a 120 px pale hero, so it must stay quiet.

References: Image 1 is the approved Collapsed village layout concept; match its dark packed-earth floor in colour and texture. Image 2 is the approved Desert ground tile; match its low contrast, soft painted detail and how quiet it is, not its colour.

Subject: flat dark packed earth seen straight from above, faint hairline cracks, a few tiny pebbles and specks of grit, very slight mottling. Very low contrast; no paving, no props, no shadows from objects, no directional streaks.

Style: hand-painted, lightly inked hairline cracks, soft and even, matching the hand-inked dark-fantasy look at low intensity.

Colour: dark muted Earth Brown around #3B2C22 to #4A3628 as the base, slightly darker cracks, a little Stone Gray #85868A in the pebbles. Values close together. No orange, no green.

Constraints: seamless and tileable on all four edges, even lighting with no vignette, full-bleed, no text, letters, runes or symbols, no logos, no border.

Output: save as a 1024x1024 PNG at {RAW}/bio_ruined_ground_raw.png""")

write("ground_scatter", f"""
Original 2D ground-scatter decal sheet for a top-down mobile dark-fantasy survivor roguelite, Ruined Kingdom biome. The pieces are laid flat on the earth floor at about 40 % opacity to break up the tiling; each piece is small (about 20 to 60 px in game).

References: Image 1 is the approved Collapsed village layout concept; match its small rubble and broken roof tiles. Image 2 is the approved Desert ground-scatter decal; match its loose arrangement, flat look and line weight.

Subject: a loose spread of about fourteen small flat pieces seen from above: stone chips, small rubble, a few broken clay roof-tile shards, two dry dead leaves, a short splintered plank. Pieces separated from each other, spread evenly, nothing large.

Style: hand-inked, thin near-black outlines, simple two-value shading, flat on the ground, no cast shadows.

Colour: stone in Slate Gray #55565B and Stone Gray #85868A, tile shards and leaves in muted Earth Brown #79543C. No orange, no green.

{MAGENTA}

Output: save as a 1536x1024 PNG at {RAW}/bio_ruined_ground_scatter_raw.png""")

write("ground_flagstones", f"""
Original 2D ground decal for a top-down mobile dark-fantasy survivor roguelite, Ruined Kingdom biome: a patch of old broken courtyard flagstones laid flat into the dark earth floor, used near walls so the courtyard still reads as paved. In game about 420 px across at about 50 % opacity.

References: Image 1 is the approved Castle courtyard layout concept; match its few broken flagstones near the walls. Image 2 is the approved Desert ground-scatter decal; match its flat look and line weight.

Subject: an irregular cluster of about ten to fourteen dark worn square and oblong flagstones, several cracked or missing, dirt showing in the gaps, the cluster's outline ragged and thinning out at the edges. Seen straight from above, flat, no height.

Style: hand-inked, thin near-black outlines, simple two-value shading, flat, no cast shadows.

Colour: stones in dark Slate Gray #55565B to #4A3F38, gaps in dark Earth Brown. Low contrast. No orange, no green.

{MAGENTA}

Output: save as a 1024x1024 PNG at {RAW}/bio_ruined_ground_flagstones_raw.png""")

# Border pieces, made after the props so they can reuse their look.
BORDER_COMMON = (
    "References: Image 1 is the approved Castle courtyard layout concept with this kind of edge "
    "framing; match its walls, rubble and ink style exactly. Image 2 is the sheet of approved "
    "Ruined Kingdom props; reuse their designs and line weight."
)
BORDER = {
    "top": ("horizontal", "the top edge", "fills the top 60 % of the image from left to right",
            "left and right ends", "bottom edge", "repeat horizontally", "1536x1024",
            "a broken crenellated castle wall running along the top, with a collapsed gate arch, "
            "fallen blocks, a dead tree and rubble at its foot"),
    "top_b": ("horizontal", "the top edge (quieter alternate)", "fills the top 60 % of the image from left to right",
              "left and right ends", "bottom edge", "repeat horizontally", "1536x1024",
              "the same broken crenellated wall but plain: just wall, a few missing crenellations, "
              "small rubble at its foot, no arch, no tree, no landmark"),
    "side": ("vertical", "the left edge", "fills the left 60 % of the image from top to bottom",
             "top and bottom ends", "right edge", "repeat vertically", "1024x1536",
             "a broken castle wall running down the left side with a round tower stump, a "
             "roofless cottage corner, fallen blocks and rubble at its foot"),
    "side_b": ("vertical", "the left edge (quieter alternate)", "fills the left 60 % of the image from top to bottom",
               "top and bottom ends", "right edge", "repeat vertically", "1024x1536",
               "the same broken wall but plain: just wall and small rubble, a few missing blocks, "
               "no tower, no cottage, no landmark"),
    "bottom": ("horizontal", "the bottom edge", "fills the bottom 50 % of the image from left to right",
               "left and right ends", "top edge", "repeat horizontally", "1536x1024",
               "a low tumbled wall and rubble heap along the bottom, a broken iron fence, two "
               "tilted headstones and a fallen beam, lower than the top wall"),
}
for key, (axis, edge, fill, ends, ragged, repeat, size, subject) in BORDER.items():
    write(f"border_{key}", f"""
Original 2D arena-border piece for a top-down mobile dark-fantasy survivor roguelite: {edge} strip of the Ruined Kingdom biome. The arena is a large square of dark packed earth; this border frames its edge so that reaching the edge looks like the ruined walls of a fallen castle instead of a hard stop. In game the border band is about 360 px deep on a portrait 1080x1920 screen; the hero is about 120 px tall.

{BORDER_COMMON}

Subject: A long {axis} band that {fill}: {subject}. Dense and solid along the image edge, ending in a ragged, irregular {ragged} with a few smaller pieces spilling onto the magenta. The {ends} must continue seamlessly so the strip can {repeat}: no object cut in half at those ends, the same depth at both ends.

View: three-quarter top-down view, the same camera as the layout concept.

{STYLE}

{COLOUR}

{MAGENTA}

Output: save as a {size} PNG at art_src/ruined_kingdom/border/bio_ruined_border_{key}_raw.png""")
for key, where, subject in (
    ("corner_top", "top-left", "the corner where the top wall meets the left wall: a large broken "
     "round corner tower with a dark empty top, walls leaving it to the right and downward, rubble"),
    ("corner_bottom", "bottom-left", "the corner where the left wall meets the low bottom wall: a "
     "small crumbling crypt with a dark doorway, the walls leaving it upward and to the right, "
     "rubble and a broken iron fence"),
):
    write(f"border_{key}", f"""
Original 2D arena-border corner piece for a top-down mobile dark-fantasy survivor roguelite: the {where} corner of the Ruined Kingdom biome arena border. It joins the top or bottom wall strip and the left wall strip. In game about 640 px square on a portrait 1080x1920 screen; the hero is about 120 px tall.

{BORDER_COMMON}

Subject: {subject}. Solid in the {where} corner of the image, ragged towards the opposite corner, which stays magenta.

View: three-quarter top-down view, the same camera as the layout concept.

{STYLE}

{COLOUR}

{MAGENTA}

Output: save as a 1024x1024 PNG at art_src/ruined_kingdom/border/bio_ruined_border_{key}_raw.png""")
