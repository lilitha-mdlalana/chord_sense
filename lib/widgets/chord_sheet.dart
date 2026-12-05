import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/screens/chord_detail_screen.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_view.dart';

/// Quick look at any chord: shape, sound, save, and a way into its page.
/// Opens on [position] so it shows the shape the player was looking at.
Future<void> showChordSheet(BuildContext context, String name, {int position = 0}) {
  final meta = findChordMeta(name);
  return showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    builder: (_) => _ChordSheet(name: name, meta: meta, initialPosition: position),
  );
}

class _ChordSheet extends StatefulWidget {
  final String name;
  final ChordMeta? meta;
  final int initialPosition;
  const _ChordSheet({required this.name, required this.meta, required this.initialPosition});

  @override
  State<_ChordSheet> createState() => _ChordSheetState();
}

class _ChordSheetState extends State<_ChordSheet> {
  late int _position = widget.initialPosition;
  int _play = 0;

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final meta = widget.meta;
    if (meta == null) {
      return Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 40),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Text("No shape for ${displayChord(widget.name)} in the chord library yet.",
              textAlign: TextAlign.center, style: hand(17, weight: 600, color: s.onFloor)),
          const SizedBox(height: 8),
          Text('Look it up by root and quality on the Find tab.',
              textAlign: TextAlign.center, style: hand(15, color: s.onFloorMuted)),
        ]),
      );
    }
    final pos = _position.clamp(0, voicingsOf(meta).length - 1);
    return SingleChildScrollView(
      padding: pagePadding(context, 4, 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ChordStrip(
            chord: meta,
            position: pos,
            onPosition: (p) => setState(() => _position = p),
            playToken: _play,
            nameSize: 48,
            tilt: .4,
          ),
          const SizedBox(height: 16),
          ChordActions(chord: meta, position: pos, onPlayed: () => setState(() => _play++)),
          const SizedBox(height: 6),
          TextButton.icon(
            style: TextButton.styleFrom(minimumSize: const Size(48, 48), foregroundColor: s.onFloor),
            onPressed: () {
              final nav = Navigator.of(context);
              nav.pop();
              nav.push(MaterialPageRoute(
                builder: (_) => ChordDetailScreen(chord: meta, initialPosition: pos),
              ));
            },
            icon: const Icon(Icons.open_in_full_rounded, size: 20),
            label: Text('Open ${displayChord(meta.name)}', style: hand(16, weight: 700)),
          ),
        ],
      ),
    );
  }
}
