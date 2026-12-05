import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/screens/chord_detail_screen.dart';
import 'package:chord_sense/screens/progressions_screen.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/services/progression_service.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_label.dart';
import 'package:chord_sense/widgets/hand_controls.dart';
import 'package:chord_sense/widgets/paper.dart';

/// Everything taped down. Remove with the tape button or a swipe; both undo.
class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        body: SafeArea(
          bottom: false,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: pagePadding(context, 12, 6),
                child: Semantics(
                  header: true,
                  child: Text('Saved', style: hand(28, weight: 800, informal: 50, color: s.onFloor)),
                ),
              ),
              const TabBar(tabs: [Tab(text: 'Chords'), Tab(text: 'Progressions')]),
              Expanded(
                child: TabBarView(children: [_SavedChords(), _SavedProgressions()]),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SavedChords extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return ValueListenableBuilder<Set<String>>(
      valueListenable: StorageService.savedChords,
      builder: (context, names, _) {
        final saved = getAllChords().where((c) => names.contains(c.name)).toList();
        if (saved.isEmpty) {
          return const _Empty(
            title: 'Nothing taped down yet',
            body: 'Tap Save on any chord and it sticks here, ready for tomorrow.',
          );
        }
        return ListView.separated(
          padding: pagePadding(context, 20, 32),
          itemCount: saved.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final chord = saved[i];
            return Dismissible(
              key: Key(chord.name),
              direction: DismissDirection.endToStart,
              background: const _SwipeBg(),
              onDismissed: (_) => toggleChordWithFeedback(context, chord.name),
              child: PaperStrip(
                seed: seedOf(chord.name),
                taped: true,
                padding: const EdgeInsets.fromLTRB(18, 10, 6, 10),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => ChordDetailScreen(chord: chord)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ChordLabel(chord.name, size: 30, color: s.ink),
                          Text(_where(chord), style: hand(14.5, color: s.ink)),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Remove ${displayChord(chord.name)} from Saved',
                      icon: Icon(Icons.bookmark_remove_outlined, color: s.ink),
                      onPressed: () => toggleChordWithFeedback(context, chord.name),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _where(ChordMeta c) {
    final f = chordFunctions(c);
    return f.isEmpty ? 'Colour chord' : f.take(2).map((x) => x.phrase).join(' · ');
  }
}

class _SavedProgressions extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Set<String>>(
      valueListenable: StorageService.savedProgressions,
      builder: (context, entries, _) {
        // Entries are 'progressionId|keyRoot'
        final items = <(ProgressionDef, String)>[];
        for (final e in entries) {
          final parts = e.split('|');
          if (parts.length != 2) continue;
          final def = findProgressionDef(parts[0]);
          if (def != null) items.add((def, parts[1]));
        }
        items.sort((a, b) => a.$1.name.compareTo(b.$1.name));

        if (items.isEmpty) {
          return const _Empty(
            title: 'No progressions saved',
            body: 'Open a progression, pick the key you play it in, and tap the save button up top.',
          );
        }
        return ListView.separated(
          padding: pagePadding(context, 20, 32),
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, i) {
            final (def, keyRoot) = items[i];
            return Dismissible(
              key: Key('${def.id}|$keyRoot'),
              direction: DismissDirection.endToStart,
              background: const _SwipeBg(),
              onDismissed: (_) => toggleProgressionWithFeedback(
                  context, def.id, keyRoot, '${def.name} in ${displayNote(keyRoot)}'),
              child: ProgressionTile(def: def, keyRoot: keyRoot, taped: true, showDescription: false),
            );
          },
        );
      },
    );
  }
}

class _SwipeBg extends StatelessWidget {
  const _SwipeBg();
  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return Container(
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Text('Remove', style: hand(15, weight: 700, color: s.onFloor)),
        const SizedBox(width: 6),
        Icon(Icons.bookmark_remove_outlined, color: s.onFloor),
      ]),
    );
  }
}

class _Empty extends StatelessWidget {
  final String title;
  final String body;
  const _Empty({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const TapePiece(angle: -.08, length: 96, seed: 3),
            const SizedBox(height: 18),
            Text(title, textAlign: TextAlign.center, style: hand(20, weight: 750, informal: 45, color: s.onFloor)),
            const SizedBox(height: 6),
            Text(body, textAlign: TextAlign.center, style: hand(15.5, height: 1.45, color: s.onFloorMuted)),
          ],
        ),
      ),
    );
  }
}
