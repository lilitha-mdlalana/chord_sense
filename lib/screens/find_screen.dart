import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/screens/chord_detail_screen.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/services/progression_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_label.dart';
import 'package:chord_sense/widgets/chord_view.dart';
import 'package:chord_sense/widgets/hand_controls.dart';

/// Look up any chord by root and quality: the result sits on top, the
/// pickers sit low where the thumb is.
class FindScreen extends StatefulWidget {
  const FindScreen({super.key});

  @override
  State<FindScreen> createState() => _FindScreenState();
}

class _FindScreenState extends State<FindScreen> {
  String _root = 'C';
  String _suffix = 'major';
  int _position = 0;
  int _play = 0;
  bool _more = false;

  late final List<String> _allSuffixes = () {
    final common = kCommonQualities.map((q) => q.$1).toSet();
    final seen = <String>{};
    for (final c in getAllChords()) {
      if (!common.contains(c.suffix)) seen.add(c.suffix);
    }
    final slash = seen.where((x) => x.contains('/')).toList()..sort();
    final rest = seen.where((x) => !x.contains('/')).toList();
    return [...rest, ...slash];
  }();

  ChordMeta? get _chord =>
      getAllChords().where((c) => c.key == _root && c.suffix == _suffix).firstOrNull;

  void _pick({String? root, String? suffix}) => setState(() {
        _root = root ?? _root;
        _suffix = suffix ?? _suffix;
        _position = 0;
      });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final chord = _chord;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: pagePadding(context, 12, 32),
          children: [
            Semantics(
              header: true,
              child: Text('Find a chord', style: hand(28, weight: 800, informal: 50, color: s.onFloor)),
            ),
            const SizedBox(height: 2),
            Text('Pick a root, then a quality.', style: hand(15, color: s.onFloorMuted)),
            const SizedBox(height: 18),
            if (chord != null) ...[
              ChordStrip(
                key: ValueKey(chord.name),
                chord: chord,
                position: _position,
                onPosition: (p) => setState(() => _position = p),
                playToken: _play,
                nameSize: 52,
                tilt: .5,
              ),
              const SizedBox(height: 16),
              ChordActions(
                chord: chord,
                position: _position,
                onPlayed: () => setState(() => _play++),
                extra: InkButton(
                  icon: Icons.open_in_full_rounded,
                  label: '',
                  semanticLabel: 'Open ${displayChord(chord.name)}',
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => ChordDetailScreen(chord: chord, initialPosition: _position),
                  )),
                ),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Text(
                  'No ${displayNote(_root)}${qualityLabel(_suffix)} shape in the library. Try another quality.',
                  style: hand(16, color: s.onFloor),
                ),
              ),
            FloorHeading('Root'),
            Align(alignment: Alignment.centerLeft, child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 6 * 48 + 5 * 8 + 1),
            child: Wrap(
              // 6 + 6 on every width: a 48dp chip and 8dp gap, six across.
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final k in kMajorKeys)
                  MarkChip(
                    selected: k == _root,
                    semanticLabel: 'Root ${spokenChord(k).replaceAll(' major', '')}',
                    onTap: () => _pick(root: k),
                    child: Text(displayNote(k)),
                  ),
              ],
            ))),
            FloorHeading('Quality'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final (suffix, label) in kCommonQualities) _qualityChip(suffix, label),
                if (_more)
                  for (final suffix in _allSuffixes) _qualityChip(suffix, qualityLabel(suffix)),
              ],
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                style: TextButton.styleFrom(foregroundColor: s.onFloor, minimumSize: const Size(48, 48)),
                onPressed: () => setState(() => _more = !_more),
                icon: Icon(_more ? Icons.expand_less_rounded : Icons.expand_more_rounded),
                label: Text(_more ? 'Fewer qualities' : 'More qualities (${_allSuffixes.length})',
                    style: hand(15, weight: 700)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _qualityChip(String suffix, String label) => MarkChip(
        selected: suffix == _suffix,
        semanticLabel: spokenChord('C$suffix').replaceFirst('C ', ''),
        onTap: () => _pick(suffix: suffix),
        child: Builder(builder: (c) => Text.rich(handSpan(label.isEmpty ? 'major' : label, DefaultTextStyle.of(c).style))),
      );
}
