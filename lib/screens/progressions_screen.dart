import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/screens/progression_detail_screen.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/services/progression_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_label.dart';
import 'package:chord_sense/widgets/chord_view.dart';
import 'package:chord_sense/widgets/hand_controls.dart';
import 'package:chord_sense/widgets/paper.dart';

class ProgressionsScreen extends StatelessWidget {
  const ProgressionsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final sections = <String, List<ProgressionDef>>{};
    for (final def in progressionCatalog) {
      sections.putIfAbsent(def.source, () => []).add(def);
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: pagePadding(context, 12, 32),
          children: [
            Semantics(
              header: true,
              child: Text('Progressions', style: hand(28, weight: 800, informal: 50, color: s.onFloor)),
            ),
            const SizedBox(height: 2),
            Text('Shown in C. Open one to play it in any key.', style: hand(15, color: s.onFloorMuted)),
            for (final entry in sections.entries) ...[
              FloorHeading(entry.key),
              for (final def in entry.value)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: ProgressionTile(def: def, keyRoot: 'C'),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

/// A progression on a strip: its chords in [keyRoot] lettered as the title,
/// the numerals and what it is underneath.
class ProgressionTile extends StatelessWidget {
  final ProgressionDef def;
  final String keyRoot;
  final bool taped;
  final bool showDescription;

  const ProgressionTile({
    super.key,
    required this.def,
    required this.keyRoot,
    this.taped = false,
    this.showDescription = true,
  });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final chords = resolveProgression(def, keyRoot);
    final shown = chords.length > 6 ? chords.take(6).toList() : chords;
    final spoken = chords.map(spokenChord).join(', ');

    return Semantics(
      button: true,
      label: '${def.name}, in ${spokenChord(keyDisplayName(def, keyRoot))}: $spoken. ${def.description}',
      excludeSemantics: true,
      child: PaperStrip(
        seed: seedOf(def.id + keyRoot),
        taped: taped,
        padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
        onTap: () => Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => ProgressionDetailScreen(def: def, initialKey: keyRoot),
        )),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 4,
                    runSpacing: 2,
                    children: [
                      for (var i = 0; i < shown.length; i++) ...[
                        ChordLabel(shown[i], size: 22, color: s.ink),
                        if (i < shown.length - 1) Icon(Icons.arrow_forward_rounded, size: 15, color: s.ink),
                      ],
                      if (chords.length > shown.length)
                        Text('+${chords.length - shown.length} more', style: hand(14, weight: 600, color: s.ink)),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${def.name}  ·  ${def.styles.map(genreLabel).join(', ')}',
                    style: hand(14, weight: 700, color: s.red),
                  ),
                  if (showDescription) ...[
                    const SizedBox(height: 3),
                    Text(def.description, style: hand(14.5, height: 1.35, color: s.ink)),
                  ] else ...[
                    const SizedBox(height: 3),
                    Text('in ${displayNote(spellKeyRoot(keyRoot, minor: def.minorKey))} ${def.minorKey ? 'minor' : 'major'}',
                        style: hand(14.5, color: s.ink)),
                  ],
                ],
              ),
            ),
            // iOS disclosure idiom only; on Android the whole strip is the affordance.
            if (Theme.of(context).platform == TargetPlatform.iOS) Icon(Icons.chevron_right_rounded, color: s.ink),
          ],
        ),
      ),
    );
  }
}
