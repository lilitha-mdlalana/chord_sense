---
name: ChordSense
description: A daily chord on a torn paper strip, taped to the stage floor.
colors:
  stage-floor: "#17161A"
  floor-raised: "#0F0E11"
  on-floor: "#F5F3EE"
  on-floor-muted: "#B9B6AE"
  floor-line: "#34313A"
  paper: "#F5F3EE"
  ink: "#121212"
  red-marker: "#C21E34"
  spike-tape: "#F2E640"
  masking-tape: "#D9D2C0D9"
  rehearsal-floor: "#DDD9D1"
  rehearsal-floor-raised: "#D2CEC5"
  on-rehearsal-floor-muted: "#45423C"
  rehearsal-floor-line: "#BDB8AE"
  paper-light: "#FBFAF6"
  masking-tape-light: "#C9C2AECC"
typography:
  chord-hero:
    fontFamily: "Permanent Marker"
    fontSize: "64px"
    fontWeight: 400
    lineHeight: 1.1
  chord-inline:
    fontFamily: "Permanent Marker"
    fontSize: "22px"
    fontWeight: 400
    lineHeight: 1.1
  display:
    fontFamily: "Shantell Sans"
    fontSize: "28px"
    fontWeight: 800
    fontVariation: "'wght' 800, 'INFM' 50"
  headline:
    fontFamily: "Shantell Sans"
    fontSize: "20px"
    fontWeight: 750
    fontVariation: "'wght' 750, 'INFM' 45"
  title:
    fontFamily: "Shantell Sans"
    fontSize: "16px"
    fontWeight: 750
    fontVariation: "'wght' 750, 'INFM' 40"
  body:
    fontFamily: "Shantell Sans"
    fontSize: "16px"
    fontWeight: 400
    lineHeight: 1.45
    fontVariation: "'wght' 400, 'INFM' 20"
  body-small:
    fontFamily: "Shantell Sans"
    fontSize: "14px"
    fontWeight: 400
    lineHeight: 1.4
    fontVariation: "'wght' 400, 'INFM' 20"
  label:
    fontFamily: "Shantell Sans"
    fontSize: "16px"
    fontWeight: 700
    fontVariation: "'wght' 700, 'INFM' 30"
  numeral:
    fontFamily: "Shantell Sans"
    fontSize: "16px"
    fontWeight: 800
    fontVariation: "'wght' 800, 'INFM' 50"
rounded:
  scissor: "22px 18px 24px 17px"
  stadium: "999px"
  snackbar: "6px"
spacing:
  chip-gap: "8px"
  action-gap: "10px"
  strip-gap: "12px"
  header-gap: "18px"
  gutter: "20px"
  heading-above: "28px"
  heading-below: "10px"
  max-content: "640px"
components:
  button-tape:
    backgroundColor: "{colors.spike-tape}"
    textColor: "{colors.ink}"
    typography: "{typography.label}"
    rounded: "{rounded.scissor}"
    padding: "0 18px"
    height: "52px"
  button-ink:
    backgroundColor: "transparent"
    textColor: "{colors.on-floor}"
    typography: "{typography.label}"
    rounded: "{rounded.scissor}"
    padding: "0 14px"
    height: "52px"
  chip-mark:
    backgroundColor: "transparent"
    textColor: "{colors.on-floor}"
    rounded: "{rounded.stadium}"
    padding: "0 14px"
    height: "48px"
  chip-mark-selected:
    backgroundColor: "{colors.spike-tape}"
    textColor: "{colors.ink}"
    rounded: "{rounded.stadium}"
    padding: "0 14px"
    height: "48px"
  chip-chord:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    typography: "{typography.chord-inline}"
    rounded: "{rounded.stadium}"
    padding: "0 12px"
    height: "48px"
  paper-strip:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    padding: "18px 18px 16px 18px"
  nav-bar:
    backgroundColor: "{colors.floor-raised}"
    textColor: "{colors.on-floor-muted}"
  nav-indicator:
    backgroundColor: "{colors.spike-tape}"
    textColor: "{colors.ink}"
  snackbar:
    backgroundColor: "{colors.paper}"
    textColor: "{colors.ink}"
    rounded: "{rounded.snackbar}"
---

# Design System: ChordSense

## Overview

**Creative North Star: "The Stage-Floor Setlist"**

Every chord, progression and note is a torn strip of printer paper, lettered in black marker and stuck to a matte stage floor. Masking tape holds the paper down; fluoro spike tape marks what you can press and what is chosen, saved or sounding. The app is the setlist taped at the player's feet: read at a glance, between strums, with a guitar on the lap.

The system is hand-made all the way down. UI text is set in a calm hand (Shantell Sans, with its informal axis turned up for headings), chord names in a marker, and chord diagrams are drawn as wobbly marker strokes with small ink dots, never rendered by a library. Density is low: one paper strip leads each screen, and everything else sits on the floor beneath it in one reading column.

Two floors carry the same paper. The default is a stage-floor black; the light appearance is a rehearsal-room floor. Paper, ink, red marker and spike tape stay the same on both, so a strip reads identically in either.

**Key Characteristics:**
- Torn paper strips on a flat matte floor; paper is the only raised surface.
- Ink and red marker on paper, light hand-lettering on the floor.
- Spike-tape yellow means "press this" or "this one is chosen", nothing else.
- Chord names in marker, everything else in hand; diagrams at one fixed scale.
- Uneven, scissor-cut corners on buttons; stadium outlines on chips.

## Colors

A near-black floor, off-white paper, black and red ink, and one fluorescent yellow that only ever marks interaction.

### Primary
- **Spike-Tape Yellow** (spike-tape): the primary action fill ("Play it"), the selected chip, the navigation indicator, the held outline of a saved Save button, the saved-state icon button fill, and the fresh tape laid on a saved or sounding strip. Text on it is always ink.

### Secondary
- **Red Marker** (red-marker): on paper only. Roman numerals in the function line, the progression's name line, the "played" tick, muted-string crosses in diagrams, and the circle around the current chord in a progression. Also the Undo action on the paper snackbar.

### Neutral
- **Stage Floor** (stage-floor): the dark ground behind everything, including app bars and sheets.
- **Floor Raised** (floor-raised): navigation bar and rail; slightly deeper than the floor, never lighter.
- **Chalk on Floor** (on-floor): headings, body text, icons and button outlines on the dark floor.
- **Worn Chalk** (on-floor-muted): secondary text on the floor only (dates, helper lines, empty-state body, unselected nav labels). It holds AA on the floor.
- **Floor Seam** (floor-line): dividers and tab-bar rule on the floor.
- **Printer Paper** (paper): every strip, the chord sheet's strips, and the snackbar.
- **Sharpie Black** (ink): all text, icons and diagram strokes on paper, and text on spike tape.
- **Masking Tape** (masking-tape): translucent beige tape pieces that hold paper down at corners or along an edge. Decorative; carries no meaning.
- **Rehearsal Floor** (rehearsal-floor), **Rehearsal Floor Raised** (rehearsal-floor-raised), **Rehearsal Seam** (rehearsal-floor-line), **Pencil on Floor** (on-rehearsal-floor-muted), **Bright Paper** (paper-light), **Masking Tape, Light** (masking-tape-light): the light appearance's floor set. Ink is sharpie black on both floors.

### Named Rules
**The Spike Tape Rule.** Spike-tape yellow appears only on something you can press, or on the one thing that is selected, saved or sounding. Tape that only holds paper down is neutral masking tape. If an element is yellow and pressing or choosing it does nothing, it is wrong.

**The One Solid Yellow Rule.** A screen has at most one solid yellow action. A held state on a secondary button (Saved) turns its outline yellow at 3px and leaves the fill clear.

**The No Greys on Paper Rule.** Paper carries sharpie black and red marker, nothing else: no grey text, no greyed-out controls. Where a control would disable, redesign the behaviour instead; the shape pager wraps around so neither arrow ever greys out. Muted text belongs on the floor.

## Typography

**Display Font:** Permanent Marker (chord letters and every digit 9)
**Body Font:** Shantell Sans, variable on `wght` and `INFM` (all UI text and chord suffixes)

**Character:** A calm, legible hand for reading and a fat marker for the one word that matters on each strip, the chord. Headings push the informal axis (INFM 40 to 50) and weight (750 to 800) so they look written, while body stays tidy (INFM 20).

### Hierarchy
- **Chord hero** (Permanent Marker, 64px on Today, 52px on Find, 1.1): the chord name on the lead strip.
- **Chord inline** (Permanent Marker, 21 to 26px): chord names in progression rows, chips, tiles and the progression app bar.
- **Display** (Shantell 800, INFM 50, 28px): the screen title on each tab ("Today's chord", "Find a chord", "Progressions", "Saved").
- **Headline** (Shantell 750, INFM 45, 20px): floor headings ("Root", "Quality", "Key", "Progressions with B9"). 28px above, 10px below.
- **Title** (Shantell 750, INFM 40, 16px): a strip's own title, e.g. a progression label.
- **Body** (Shantell 400, INFM 20, 16px, 1.45): practice prompts and descriptions.
- **Body small** (Shantell 400, 14 to 15px): helper lines, dates, genres, "in G major".
- **Label** (Shantell 700, INFM 30, 16px): buttons and chips; the primary tape button runs 17px at 750, INFM 40.
- **Numeral** (Shantell 800, INFM 50, 16px, red marker): roman numerals, which carry the chord's own extension (V9, vi7, IVmaj7).

### Named Rules
**The Marker Is for Chords Rule.** Permanent Marker sets the chord letter only. Suffixes are set in Shantell Sans at 0.66 of the letter size (0.56 when longer than three characters), because the marker's m reads as M and its 5 as s.

**The Nine Rule.** Every 9 in a chord name, suffix, numeral or quality chip is set in Permanent Marker; Shantell's straight-tailed 9 reads as q.

**The Drawn Accidental Rule.** Flats and sharps in marker chord names are painted strokes sized to the letter, not font glyphs. Screen readers hear the full name ("B flat minor seven").

**The Key Signature Rule.** Chords are spelled by the key's signature: B♭ in F, A♯ only where the key is sharp; minor keys use their common spelling (F♯ minor, not G♭ minor). Numerals always sit beside the actual chord names in the chosen key.

## Layout

One reading column on every width. Phones get 20px side gutters; once the window is wider than 680px the column centres at a maximum of 640px. Pushed pages on wide screens place the whole page, app bar included, in that column so the back button lines up with content.

Each tab opens with a display title and a muted one-line subtitle, 18px of floor, then the lead paper strip. Actions sit 16 to 18px under the strip in one row: the solid tape button takes the larger share (5:4 against Save), with an optional square ink button at the end. Strips in lists stack 12px apart. Chips wrap with 8px gaps; the root picker is fixed at six chips a row on every width.

Navigation is a bottom NavigationBar below 840px and a NavigationRail at 840px and up. Bottom-nav labels clamp at 115% text scale so "Progressions" stays on one line; the screens themselves scale fully. The progression grid runs two columns, three in the wide column (except four-chord progressions, which keep two).

**The Glance and One Thumb Rule.** Every touch target is at least 48px (buttons 52px). Pickers sit low where the thumb is; the result sits on top.

## Elevation & Depth

The floor is flat. Depth exists only where paper lies on it: each strip casts a soft shadow that follows its torn outline (black at 22% alpha, 2.5px down, 4px blur). The sounding strip in a progression lifts: shadow to 38% alpha, 7px down, 10px blur, and the strip scales to 1.035. Nothing on the floor (buttons, chips, nav) casts a shadow.

### Shadow Vocabulary
- **Paper at rest** (torn-path shadow, black 22%, 0 2.5px, blur 4px): every paper strip.
- **Paper lifted** (torn-path shadow, black 38%, 0 7px, blur 10px): the strip that is sounding.

### Named Rules
**The Only Paper Lifts Rule.** Elevation is a property of paper on the floor, never of controls. A floor element that needs emphasis gets spike tape, not a shadow.

## Shapes

Paper strips are clipped to a torn path: ragged top and bottom edges (6 to 16px steps, up to 3.2px deep) and gently uneven sides, seeded by content so a strip tears the same way every time. Lead strips tilt a fraction of a degree (-0.6 to 0.5); dense lists stay straight. Tape pieces are short strips with zig-zag torn ends and a faint woven texture, 22px tall.

Buttons use scissor-cut corners (22 / 18 / 24 / 17px), never a uniform radius. Chips and chord chips are stadiums. The streak mark uses the same uneven-corner idea at a smaller size. Only the snackbar uses a plain 6px radius.

## Components

### Buttons
Strips of tape and marker outlines, confident and thumb-sized.
- **Shape:** scissor-cut corners (22 / 18 / 24 / 17px), 52px minimum height and width.
- **Tape button (primary):** solid spike tape, ink icon (24px) and label (17px, 750). One per screen ("Play it").
- **Ink button (secondary):** transparent, on-floor 2px outline, on-floor icon (22px) and label. Icon-only ink buttons carry a spoken label and a tooltip.
- **Held state:** the ink button's outline turns spike tape at 3px; fill stays clear.
- **Press:** Material ink splash only; no scale or colour shift.

### Chips
- **Mark chip:** stadium, 1.6px on-floor outline, 48px minimum, hand label 16px at 600. Selected fills with spike tape, ink label at 750, and reports its selected state to screen readers.
- **Chord chip (on paper):** stadium, 1.1px ink outline, chord name in marker at 21px. The current chord is circled in red marker at 2.4px. Tapping opens the chord sheet.

### Cards / Containers
- **Paper strip:** printer paper, torn edges, soft paper shadow, ink as the default text and icon colour. Default padding 18 / 18 / 16; lead strips 20 / 22 / 16 / 12.
- **Tape placement:** masking tape at both top corners on the lead chord strip, along the left edge on the practice note. A saved or sounding strip receives a fresh piece of spike tape across its top edge.
- **Pressable strips:** a progression strip is one tap target; its press splash is spike tape at 35% (highlight 18%).

### Navigation
- **Bar (below 840px):** floor-raised background, spike-tape pill indicator, ink icon when selected, worn-chalk icons and labels otherwise. Labels 12.5px, 700 selected / 500 rest, clamped to 115% text scale.
- **Rail (840px and up):** same colours, labels always shown at 13px, grouped near the top.
- **Pushed pages:** standard app bar on the floor with no tint or scroll elevation; system back and edge-swipe back apply.

### Feedback
- **Save snackbar:** floating paper slip, ink text at 15px 600, red-marker Undo. Copy speaks in the world: "B9 taped to Saved", "taken off Saved". Shown for 3 seconds.

### Chord Diagram (signature)
- Drawn in marker on paper at one fixed scale everywhere: 24px between strings, 30px between frets, at least four fret rows.
- Strokes 2px with a seeded wobble; the nut is a 6px stroke when the shape starts at fret 1.
- Small ink dots (radius 0.26 of the string gap), barres as one thick stroke, red crosses for muted strings, open rings for open strings, finger numbers under the strings, base-fret number at the left for shapes up the neck.
- On play, sounded strings shiver for 1.4s; under reduced motion they stay still.
- Speaks as a string-by-string description ("low E muted, A fret 2, ...").

### Chord Label (signature)
- Marker letter, painted accidental, hand-face suffix, marker 9s; one semantic node spoken in full.

## Do's and Don'ts

### Do:
- **Do** reserve spike-tape yellow (#F2E640) for pressable, selected, saved or sounding elements; hold paper down with neutral masking tape.
- **Do** keep paper to sharpie black and red marker; put muted text on the floor.
- **Do** wrap pagers and cycles around instead of disabling an arrow on paper.
- **Do** set chord letters and every 9 in Permanent Marker, and suffixes in Shantell Sans.
- **Do** draw every chord diagram at the fixed 24px string / 30px fret scale.
- **Do** spell chords by the key signature and give numerals their extension (V9, ii7).
- **Do** give every control a 48px minimum target and a spoken name in full ("B flat minor seven").
- **Do** zero every transition and stop string vibration when the system asks to reduce motion.
- **Do** clamp bottom-nav labels at 115% text scale and let screen content scale fully.

### Don't:
- **Don't** use yellow for decoration, headings or tape that only holds paper down.
- **Don't** put grey text or greyed-out, disabled controls on paper.
- **Don't** set chord suffixes, UI text or headings in the marker face.
- **Don't** scale a chord diagram to fit a container; size the container to the diagram.
- **Don't** give floor controls shadows or uniform-radius corners; only paper lifts.
- **Don't** render ♭ and ♯ in the marker face from font glyphs; paint them.
