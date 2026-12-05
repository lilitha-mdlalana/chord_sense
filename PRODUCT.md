# Product

<!-- impeccable:product-schema 1 -->

## Platform

adaptive

## Users

Intermediate guitar players and songwriters. They already know their open chords and basic shapes. They come to ChordSense for harmony they can use: progressions, alternate voicings, and how a chord behaves in different keys, to write with or jam over.

## Product Purpose

A daily guitar practice ritual. Each day the app offers one chord, shows where it lives musically (key, function, common progressions), lets the player hear it, and sends them off with a practice prompt. The ritual brings players back; the progression catalog, voicings, and chord lookup make each session worth the time. Success means a player opens the app with the guitar in hand most days and leaves with something new under their fingers.

## Positioning

Unlike a chord dictionary, ChordSense frames every chord in context: its function in a key, the progressions it belongs to, and the progressions transposed into all 12 keys with up to 5 positions up the neck and alternate shapes. It also plays every shape back on a guitar soundfont.

## Operating Context

- The player has a guitar on their lap or a strap on, with the phone propped up or held in one hand. Taps are quick, glances are short, and reading happens between strums.
- Sessions are short and daily. A streak counts consecutive days the app was opened.
- Audio playback uses a bundled guitar soundfont (`assets/soundfonts/guitar.sf2`) through MIDI. Playback can fail silently today.

## Capabilities and Constraints

- Flutter app shipping to Android (a signed release pipeline exists) and iOS. Each platform's conventions apply: system back, edge-swipe back, safe areas, Dynamic Type / font scale, dark appearance.
- Features:
  - Daily chord with shuffle, plus a 🔥 streak.
  - Chord detail: diagram, genres, key, role, practice prompt, common progressions.
  - Chord bottom sheet with position paging.
  - Progression catalog (Essentials I–III, By Style) playable in 12 keys, with 5 positions and Standard/Alternate shapes, and a "Play all" option.
  - Saved chords and saved progressions, kept per key.
  - Local persistence through shared_preferences.
- Chord diagrams are currently drawn by the `flutter_guitar_chord` package. The chord data comes from `guitar_chord_library`.
- Planned: a way to look up any specific chord (root + quality). It doesn't exist yet.
- Terminology: chord names (C, Am7, F#m7), roman-numeral function (I, vi, IV, V), "position" = a voicing up the neck, "shape" = standard vs. alternate fingering.

## Brand Commitments

- Name: **ChordSense**. App icon source: `assets/icon_source.svg`, `assets/app_icon_1024.png`.
- The user made this visual direction binding: **a handwritten, hand-drawn / hand-written feel.**

## Evidence on Hand

- Real content: the chord metadata, practice prompts, progression definitions, and descriptions in `lib/services/chord_service.dart` and `lib/services/progression_service.dart`.
- None on hand: user testimonials, usage numbers, or ratings. Do not invent any.

## Product Principles

1. **Guitar in hand first.** Every core action (hear it, see the shape, save it, find a chord) works in a glance and one thumb.
2. **Context over catalog.** A chord is always shown with where it lives: its key, its function, the progressions it belongs to.
3. **Theory as a tool, not a test.** Use real terms (roman numerals, function) because these players use them, but always pair them with the actual chord names in the chosen key.
4. **A daily ritual, not a gamified habit.** The streak and prompt invite the player back; they never nag or punish.

## Accessibility & Inclusion

- Body text must meet WCAG AA contrast, in both light and dark appearance.
- Touch targets of at least 48dp on Android and 44pt on iOS.
- Every interactive control needs a screen-reader label and its state.
- Respect the system font size and Reduce Motion / Remove animations settings.
