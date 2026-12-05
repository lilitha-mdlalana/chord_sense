import 'package:chord_sense/models/chord_data.dart';

/// Chord naming for display and for screen readers.
///
/// The chord library names chords 'Amajor', 'Aminor', 'Bbm7'… Players write
/// 'A', 'Am', 'B♭m7'. Everything the player sees goes through here.

final _rootRe = RegExp(r'^([A-G])([b#]?)(.*)$');

class ChordParts {
  final String letter; // 'B'
  final String accidental; // '', 'b' or '#'
  final String suffix; // display suffix: '', 'm', 'm7', 'maj7', '7/G'…
  const ChordParts(this.letter, this.accidental, this.suffix);

  /// Plain-text display with real music glyphs: 'B♭m7'.
  String get display => '$letter${_glyph(accidental)}$suffix';
}

String _glyph(String acc) => acc == 'b' ? '♭' : (acc == '#' ? '♯' : '');

/// Parse either a library name ('Bbmajor') or a display name ('Bb', 'Am7').
ChordParts chordParts(String name) {
  final m = _rootRe.firstMatch(name);
  if (m == null) return ChordParts(name, '', '');
  var suffix = m.group(3)!;
  if (suffix == 'major') suffix = '';
  if (suffix == 'minor') suffix = 'm';
  suffix = suffix.replaceAll('b5', '♭5').replaceAll('b9', '♭9').replaceAll('#', '♯');
  // Slash basses: '/Bb' → '/B♭'
  suffix = suffix.replaceAllMapped(RegExp(r'/([A-G])b'), (x) => '/${x[1]}♭');
  return ChordParts(m.group(1)!, m.group(2)!, suffix);
}

String displayChord(String name) => chordParts(name).display;

/// Display a key root: 'Bb' → 'B♭'.
String displayNote(String root) => chordParts(root).display;

const _letters = {'A': 'A', 'B': 'B', 'C': 'C', 'D': 'D', 'E': 'E', 'F': 'F', 'G': 'G'};

const _spokenSuffix = <String, String>{
  '': 'major',
  'm': 'minor',
  '7': 'seven',
  'maj7': 'major seven',
  'm7': 'minor seven',
  'm7♭5': 'half diminished',
  'dim': 'diminished',
  'dim7': 'diminished seven',
  'aug': 'augmented',
  'sus2': 'sus two',
  'sus4': 'sus four',
  '7sus4': 'seven sus four',
  'add9': 'add nine',
  '9': 'nine',
  'maj9': 'major nine',
  'm9': 'minor nine',
  '6': 'six',
  'm6': 'minor six',
  '11': 'eleven',
  'm11': 'minor eleven',
  '13': 'thirteen',
  '5': 'power chord',
};

/// Screen-reader name: 'B♭m7' → 'B flat minor seven'.
String spokenChord(String name) {
  final p = chordParts(name);
  final acc = p.accidental == 'b' ? ' flat' : (p.accidental == '#' ? ' sharp' : '');
  final suffix = _spokenSuffix[p.suffix] ?? p.suffix.replaceAll('♭', ' flat ').replaceAll('♯', ' sharp ');
  return '${_letters[p.letter] ?? p.letter}$acc $suffix'.trim();
}

/// Display order and labels for the lookup's quality picker.
/// Library suffix → label the player reads.
const kCommonQualities = <(String, String)>[
  ('major', 'major'),
  ('minor', 'm'),
  ('7', '7'),
  ('maj7', 'maj7'),
  ('m7', 'm7'),
  ('sus2', 'sus2'),
  ('sus4', 'sus4'),
  ('add9', 'add9'),
  ('6', '6'),
  ('9', '9'),
  ('dim', 'dim'),
  ('m7b5', 'm7♭5'),
];

String qualityLabel(String suffix) {
  for (final q in kCommonQualities) {
    if (q.$1 == suffix) return q.$2;
  }
  return chordParts('C$suffix').suffix;
}

// --- Where a chord lives -----------------------------------------------------

const _flatNames = ['C', 'Db', 'D', 'Eb', 'E', 'F', 'Gb', 'G', 'Ab', 'A', 'Bb', 'B'];
const _semi = {
  'C': 0, 'Db': 1, 'C#': 1, 'D': 2, 'Eb': 3, 'D#': 3, 'E': 4, 'F': 5, 'Gb': 6,
  'F#': 6, 'G': 7, 'Ab': 8, 'G#': 8, 'A': 9, 'Bb': 10, 'A#': 10, 'B': 11,
};

/// One place a chord lives: numeral 'vi' in key 'C major'.
class ChordFunction {
  final String numeral;
  final String keyRoot;
  const ChordFunction(this.numeral, this.keyRoot);
  /// Non-breaking spaces keep 'IVmaj7 in F major' on one line.
  String get keyName => '${displayNote(keyRoot)}\u00A0major';
  String get phrase => '$numeral\u00A0in\u00A0$keyName';
}

/// The major keys this chord naturally belongs to, most common use first.
/// Empty for colours that sit outside a plain major key (aug, mmaj7…).
List<ChordFunction> chordFunctions(ChordMeta chord) {
  final root = _semi[chord.key];
  if (root == null) return const [];
  final base = chord.suffix.split('/').first;

  // (degree in semitones above the key root, numeral)
  List<(int, String)> degrees;
  const majorFamily = {'major', '6', '69', 'add9', 'sus2', 'sus4', 'sus2sus4', '5'};
  const maj7Family = {'maj7', 'maj9', 'maj11', 'maj13'};
  const domFamily = {'7', '9', '11', '13', '7sus4', '7b9', '7#9', '7b5', '9#11', 'aug7', 'aug9', '9b5', 'alt'};
  const minorFamily = {'minor', 'm6', 'm69', 'madd9'};
  const minor7Family = {'m7', 'm9', 'm11'};

  if (majorFamily.contains(base)) {
    degrees = [(0, 'I'), (5, 'IV'), (7, 'V')];
  } else if (maj7Family.contains(base)) {
    degrees = [(0, 'I$base'), (5, 'IV$base')];
  } else if (domFamily.contains(base)) {
    // Name the numeral with the chord's own extension: B9 is V9, not V7.
    final ext = RegExp(r'^(7|9|11|13)$').hasMatch(base) ? base : '7';
    degrees = [(7, 'V$ext')];
  } else if (minorFamily.contains(base)) {
    degrees = [(9, 'vi'), (2, 'ii'), (4, 'iii')];
  } else if (minor7Family.contains(base)) {
    final ext = base.substring(1);
    degrees = [(9, 'vi$ext'), (2, 'ii$ext'), (4, 'iii$ext')];
  } else if (base == 'm7b5') {
    degrees = [(11, 'viiø')];
  } else if (base == 'dim' || base == 'dim7') {
    degrees = [(11, 'vii°')];
  } else {
    return const [];
  }

  return [
    for (final (deg, numeral) in degrees)
      ChordFunction(numeral, _flatNames[(root - deg + 12) % 12]),
  ];
}
