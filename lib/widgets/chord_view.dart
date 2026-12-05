import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/services/audio_service.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_label.dart';
import 'package:chord_sense/widgets/chord_sheet.dart';
import 'package:chord_sense/widgets/hand_controls.dart';
import 'package:chord_sense/widgets/hand_diagram.dart';
import 'package:chord_sense/widgets/paper.dart';

List<ChordVoicing> voicingsOf(ChordMeta m) => m.voicings.isEmpty
    ? [ChordVoicing(frets: m.frets, fingers: m.fingers, baseFret: m.baseFret)]
    : m.voicings;

/// The taped strip: chord name in marker, where it lives, and its shape.
/// Owns the shape pager so Play always strums the shape on screen.
class ChordStrip extends StatelessWidget {
  final ChordMeta chord;
  final int position;
  final ValueChanged<int> onPosition;
  final int playToken;
  final double nameSize;
  final double tilt;

  const ChordStrip({
    super.key,
    required this.chord,
    required this.position,
    required this.onPosition,
    required this.playToken,
    this.nameSize = 64,
    this.tilt = -.6,
  });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final voicings = voicingsOf(chord);
    final v = voicings[position.clamp(0, voicings.length - 1)];
    final fns = chordFunctions(chord).take(2).toList();

    return ValueListenableBuilder<Set<String>>(
      valueListenable: StorageService.savedChords,
      builder: (context, saved, _) => PaperStrip(
        seed: seedOf(chord.name),
        tape: TapeAt.corners,
        taped: saved.contains(chord.name),
        tilt: tilt,
        padding: const EdgeInsets.fromLTRB(20, 22, 16, 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ChordLabel(chord.name, size: nameSize, color: s.ink),
            const SizedBox(height: 4),
            _FunctionLine(chord: chord, functions: fns),
            const SizedBox(height: 14),
            Center(
              child: HandChordDiagram(
                voicing: v,
                stringCount: chord.stringCount,
                seedKey: '${chord.name}$position',
                playToken: playToken,
              ),
            ),
            if (voicings.length > 1)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    tooltip: 'Previous shape',
                    // Wraps around, so neither arrow ever greys out on the paper.
                    onPressed: () => onPosition((position - 1 + voicings.length) % voicings.length),
                    icon: const Icon(Icons.chevron_left_rounded),
                    color: s.ink,
                  ),
                  Flexible(
                    child: Semantics(
                      liveRegion: true,
                      child: Text('Shape ${position + 1} of ${voicings.length}',
                          textAlign: TextAlign.center,
                          style: hand(14, weight: 650, color: s.ink)),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Next shape',
                    onPressed: () => onPosition((position + 1) % voicings.length),
                    icon: const Icon(Icons.chevron_right_rounded),
                    color: s.ink,
                  ),
                ],
              )
            else
              const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _FunctionLine extends StatelessWidget {
  final ChordMeta chord;
  final List<ChordFunction> functions;
  const _FunctionLine({required this.chord, required this.functions});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final base = hand(16, weight: 500, color: s.ink);
    final numeral = hand(16, weight: 800, informal: 50, color: s.red);
    if (functions.isEmpty) {
      return Text('Colour chord · ${chordParts(chord.name).suffix} on ${displayNote(chord.key)}', style: base);
    }
    return Text.rich(
      TextSpan(children: [
        for (var i = 0; i < functions.length; i++) ...[
          if (i > 0) TextSpan(text: '  ·  ', style: base),
          handSpan(functions[i].numeral, numeral),
          TextSpan(text: '\u00A0in\u00A0${functions[i].keyName}', style: base),
        ],
      ]),
    );
  }
}

/// Everything below the strip: practice note and the progressions it lives in.
class ChordContext extends StatelessWidget {
  final ChordMeta chord;
  const ChordContext({super.key, required this.chord});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: 22),
        PaperStrip(
          seed: seedOf('${chord.name}note'),
          tape: TapeAt.left,
          tilt: .5,
          padding: const EdgeInsets.fromLTRB(24, 14, 18, 14),
          // The lead-in runs into the sentence, written the way a note is.
          child: Text.rich(TextSpan(children: [
            TextSpan(text: 'Try this: ', style: hand(16, weight: 800, informal: 60, color: s.red, height: 1.45)),
            TextSpan(text: chord.practicePrompt, style: hand(16, height: 1.45, color: s.ink)),
          ])),
        ),
        FloorHeading('Progressions with ${displayChord(chord.name)}'),
        for (final p in chord.progressions)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: ProgressionStrip(progression: p, highlight: chord.name),
          ),
        const SizedBox(height: 24),
        Text(_genres(chord.genres), style: hand(14, color: s.onFloorMuted)),
        const SizedBox(height: 32),
      ],
    );
  }

  String _genres(List<String> g) => 'Heard in ${g.map(genreLabel).join(', ')}';
}

String genreLabel(String g) => switch (g.toUpperCase()) {
      'RNB' => 'R&B',
      'ALT ROCK' => 'alt-rock',
      _ => g.toLowerCase(),
    };

/// 'POP CLASSIC' → 'Pop classic'; keeps roman-numeral words ('II V I').
String sentenceCase(String label) {
  final words = label.split(' ');
  final out = words.map((w) => RegExp(r'^[IVX\-]+$').hasMatch(w) ? w : w.toLowerCase()).join(' ');
  return out.isEmpty ? out : out[0].toUpperCase() + out.substring(1);
}

/// A row of tappable chord names on a paper strip; the current chord is
/// circled in red marker.
class ProgressionStrip extends StatelessWidget {
  final Progression progression;
  final String highlight;
  const ProgressionStrip({super.key, required this.progression, required this.highlight});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final p = progression;
    return PaperStrip(
      seed: seedOf(p.label + highlight),
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: Text(sentenceCase(p.label), style: hand(16, weight: 750, informal: 40, color: s.ink))),
              Text(genreLabel(p.genre), style: hand(14, color: s.ink)),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 2,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < p.chords.length; i++) ...[
                ChordChip(name: p.chords[i], circled: _same(p.chords[i], highlight)),
                if (i < p.chords.length - 1)
                  ExcludeSemantics(child: Icon(Icons.arrow_forward_rounded, size: 16, color: s.ink)),
              ],
            ],
          ),
        ],
      ),
    );
  }

  bool _same(String a, String b) => displayChord(a) == displayChord(b);
}

/// A chord you can tap to see and hear, lettered on paper.
class ChordChip extends StatelessWidget {
  final String name;
  final bool circled;
  final int position;
  const ChordChip({super.key, required this.name, this.circled = false, this.position = 0});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return Semantics(
      button: true,
      label: '${spokenChord(name)}${circled ? ', this chord' : ''}. Show shape',
      excludeSemantics: true,
      child: Material(
        color: Colors.transparent,
        shape: StadiumBorder(
          side: BorderSide(color: circled ? s.red : s.ink, width: circled ? 2.4 : 1.1),
        ),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => showChordSheet(context, name, position: position),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 48, minWidth: 52),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Center(widthFactor: 1, child: ChordLabel(name, size: 21, color: s.ink)),
            ),
          ),
        ),
      ),
    );
  }
}

/// Play + Save (+ an optional extra) under a chord strip.
class ChordActions extends StatelessWidget {
  final ChordMeta chord;
  final int position;
  final VoidCallback onPlayed;
  final Widget? extra;
  const ChordActions({super.key, required this.chord, required this.position, required this.onPlayed, this.extra});

  @override
  Widget build(BuildContext context) {
    final voicings = voicingsOf(chord);
    final v = voicings[position.clamp(0, voicings.length - 1)];
    return Row(
      children: [
        Expanded(
          flex: 5,
          child: TapeButton(
            icon: Icons.play_arrow_rounded,
            label: 'Play it',
            onPressed: () {
              onPlayed();
              playWithFeedback(context, v.frets, v.baseFret);
            },
          ),
        ),
        const SizedBox(width: 10),
        Expanded(flex: 4, child: SaveChordButton(chordName: chord.name)),
        if (extra != null) ...[const SizedBox(width: 10), extra!],
      ],
    );
  }
}

/// Looks a chord up by name; null when the library has no shape for it.
ChordMeta? chordFor(String name) => findChordMeta(name);
