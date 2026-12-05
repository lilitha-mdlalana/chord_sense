---
version: 1
slug: "lib-app-shell-dart"
primary_target: "lib/app_shell.dart"
related_targets: ["lib/screens"]
---

# ChordSense app: surface brief

Scope: the whole native app (Today, Find, Progressions, Progression detail, Chord detail, chord sheet, Saved). Visitor mode: **Operate**.
Audience/job: intermediate players and songwriters on their daily practice ritual, guitar in hand. They hear today's chord, see its shape and where it lives, save it, find any chord, and play progressions in any key.
Constraints: Material 3 structure on Android and HIG behaviours on iOS (system back, edge-swipe, safe areas, font scale, reduce motion). 48dp/44pt targets, AA contrast in light and dark, a screen-reader label and state on every control. Fixes from the 2026-12-05 critique (F1–F16) are part of this build.
User pin: "handwritten, hand-drawn / written vibe"; chord diagram finger dots smaller than the current library render; add a chord lookup.

## Direction contract

THESIS: Today's chord is the setlist taped at your feet. Each chord, progression and note is a torn paper strip, lettered in black marker and held down with fluoro spike tape on a matte stage floor. Refuses the category default: a tinted Material card stack with a purple accent and library-drawn diagrams.

OWN-WORLD:
- Grounds: stage-floor black #17161A (dark) / rehearsal-room floor #E2DFD8 (light), with torn printer-paper strips #F5F3EE.
- Inks: sharpie black #121212 and red marker #C21E34. Fluoro spike-tape yellow #F2E640 appears only on what you can press or what is selected/sounding. No greys on the paper.
- Type: Shantell Sans for the UI (calm hand); a marker face only for chord names.
- Diagrams: hand-drawn with wobbly marker strokes and small ink dots, at one fixed scale. States are marks: taped = saved, ticked = practised, struck = unavailable, circled = selected.

STORY: The player opens the app and immediately sees today's chord, its function in a key and its shape, and hears it with one thumb. They save it by taping it, swipe or tap for another, and find any chord by root and quality. In Progressions, they read the chords in a chosen key and play them through while the sounding strip lifts.

FIRST VIEWPORT:
- Top bar: "Today" title and a day-streak mark, with the date under it.
- One paper strip about 60% of the screen height, taped at both top corners. It holds the chord name in marker (~64sp), the function line ("vi in C major · ii in G major", numerals in red), and the hand-drawn diagram at fixed scale.
- Below it: the primary "Play it" button (taped yellow) beside outlined Save and Another buttons.
- The practice note starts at the fold.
- Bottom: a standard NavigationBar with Today, Find, Progressions, Saved.
- Signature move: the strip itself. Playing a chord makes its strings visibly vibrate; saving lays a fresh piece of tape on the strip.

FORM: Stage-Floor Setlist, candidate 5 of 7 on the grounded list (assigned by the roll, chosen by the user after a re-roll). seed:378db35f1bf90a91

FINISH: unreviewed and undocumented is unfinished; this build ends with the finish review, the verdict, DESIGN.md, and every shipping raster carrying its provenance
