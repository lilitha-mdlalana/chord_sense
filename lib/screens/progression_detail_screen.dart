import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/services/audio_service.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/services/chord_service.dart';
import 'package:chord_sense/services/progression_service.dart';
import 'package:chord_sense/services/storage_service.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/widgets/chord_label.dart';
import 'package:chord_sense/widgets/chord_sheet.dart';
import 'package:chord_sense/widgets/chord_view.dart';
import 'package:chord_sense/widgets/hand_controls.dart';
import 'package:chord_sense/widgets/hand_diagram.dart';
import 'package:chord_sense/widgets/paper.dart';

class ProgressionDetailScreen extends StatefulWidget {
  final ProgressionDef def;
  final String initialKey;

  const ProgressionDetailScreen({super.key, required this.def, this.initialKey = 'C'});

  @override
  State<ProgressionDetailScreen> createState() => _ProgressionDetailScreenState();
}

class _ProgressionDetailScreenState extends State<ProgressionDetailScreen> {
  late String _keyRoot = widget.initialKey;
  int _position = 0;
  bool _alternate = false;

  // Loop state: which chord is sounding, which have sounded this pass.
  int _run = 0; // bumps to stop the loop in flight
  int? _sounding;
  final Set<int> _sounded = {};
  final Map<int, int> _playTokens = {};
  int _bpm = 90;
  static const _tempos = [70, 90, 110];

  final _selectedKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    // Bring a saved key (say, B) into view in the key row.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final c = _selectedKey.currentContext;
      if (c != null) Scrollable.ensureVisible(c, alignment: .5, duration: Duration.zero);
    });
  }

  List<String> get _chordNames {
    final tokens = _alternate ? alternateTokens(widget.def.roman, _position) : widget.def.roman;
    return tokens.map((t) => resolveRomanChord(t, _keyRoot, minor: widget.def.minorKey)).toList();
  }

  /// Positions every chord in this key actually has, so no chip silently
  /// repeats a shape.
  int _positionsAvailable(List<String> names) {
    var n = 5;
    for (final name in names) {
      final m = findChordMeta(name);
      if (m != null) n = min(n, voicingsOf(m).length);
    }
    return max(1, n);
  }

  ChordVoicing _voicingFor(ChordMeta meta) {
    final v = voicingsOf(meta);
    return v[_position.clamp(0, v.length - 1)];
  }

  /// Key, shape or position changed: the loop keeps going, in the new
  /// chords, from the next bar. Only the ticks start over.
  void _resetPass() => _sounded.clear();

  /// One bar of strumming per chord, round and round until Stop.
  Future<void> _playLoop() async {
    final run = ++_run;
    final messenger = ScaffoldMessenger.maybeOf(context);
    bool alive() => mounted && run == _run;
    var i = 0;
    setState(() {
      _sounded.clear();
      _sounding = 0;
    });
    while (alive()) {
      final names = _chordNames; // read each bar, so changes apply live
      if (i >= names.length) {
        i = 0;
        setState(_sounded.clear); // a new pass: ticks start over
      }
      setState(() {
        _sounding = i;
        _playTokens[i] = (_playTokens[i] ?? 0) + 1;
      });
      final meta = findChordMeta(names[i]);
      if (meta != null) {
        final v = _voicingFor(meta);
        final ok = await AudioService.playBar(v.frets, v.baseFret, _bpm, alive);
        if (!ok) {
          showSoundUnavailable(messenger);
          break;
        }
      } else {
        // No shape for this chord: hold its bar in silence.
        await Future.delayed(Duration(milliseconds: (4 * 60000 / _bpm).round()));
      }
      if (!alive()) return;
      setState(() => _sounded.add(i));
      i++;
    }
    if (alive()) setState(() => _sounding = null);
  }

  void _stop() {
    AudioService.stopAll();
    setState(() {
      _run++;
      _sounding = null;
    });
  }

  @override
  void dispose() {
    if (_sounding != null) AudioService.stopAll();
    _run++;
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final def = widget.def;
    final names = _chordNames;
    final available = _positionsAvailable(names);
    if (_position >= available) _position = available - 1;
    final playing = _sounding != null;
    final keyName = '${displayNote(spellKeyRoot(_keyRoot, minor: def.minorKey))} ${def.minorKey ? 'minor' : 'major'}';
    final metas = names.map(findChordMeta).toList();
    final rows = metas.whereType<ChordMeta>().map((m) => HandChordDiagram.sizeFor(_voicingFor(m)).height).fold<double>(0, max);

    // Title: the chords you play, in this key (each once, in order). The
    // numerals stay underneath as the red secondary line, as on the list.
    final title = <String>[];
    for (final n in names) {
      if (!title.contains(n)) title.add(n);
    }

    // Builder: measure padding and columns inside the column, not the screen.
    return ColumnPage(child: Builder(builder: (context) => Scaffold(
      appBar: AppBar(
        title: Semantics(
          label: title.map(spokenChord).join(', '),
          excludeSemantics: true,
          child: Wrap(spacing: 10, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final n in title) ChordLabel(n, size: 26, color: s.onFloor),
          ]),
        ),
        actions: [
          ValueListenableBuilder<Set<String>>(
            valueListenable: StorageService.savedProgressions,
            builder: (context, _, _) {
              final saved = StorageService.isProgressionSaved(def.id, _keyRoot);
              return IconButton(
                tooltip: saved ? 'Remove from Saved' : 'Save in $keyName',
                isSelected: saved,
                style: IconButton.styleFrom(backgroundColor: saved ? s.tape : null, minimumSize: const Size(48, 48)),
                icon: Icon(Icons.bookmark_add_outlined, color: s.onFloor),
                selectedIcon: Icon(Icons.bookmark_added_rounded, color: s.onTape),
                onPressed: () => toggleProgressionWithFeedback(context, def.id, _keyRoot, '${def.name} in $keyName'),
              );
            },
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ListView(
        padding: pagePadding(context, 4, 32),
        children: [
          Text('${def.name}  ·  ${def.styles.map(genreLabel).join(', ')}',
              style: hand(15, weight: 750, informal: 40, color: s.red)),
          const SizedBox(height: 6),
          Text(def.description, style: hand(16, height: 1.45, color: s.onFloor)),
          FloorHeading('Key'),
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                for (final k in kMajorKeys) ...[
                  MarkChip(
                    key: k == _keyRoot ? _selectedKey : null,
                    selected: k == _keyRoot,
                    semanticLabel: '${spokenChord(k).replaceAll(' major', '')} ${def.minorKey ? 'minor' : 'major'}',
                    onTap: () => setState(() {
                      _keyRoot = k;
                      _resetPass();
                    }),
                    child: Text(def.minorKey ? '${displayNote(spellKeyRoot(k, minor: true))}m' : displayNote(k)),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          FloorHeading('Shape'),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Standard')),
              ButtonSegment(value: true, label: Text('Alternate')),
            ],
            selected: {_alternate},
            onSelectionChanged: (v) => setState(() {
              _alternate = v.first;
              _resetPass();
            }),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (var i = 0; i < available; i++)
                MarkChip(
                  selected: i == _position,
                  semanticLabel: 'Position ${i + 1}',
                  onTap: () => setState(() {
                    _position = i;
                    _resetPass();
                  }),
                  child: Text('${i + 1}'),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            'Position moves every shape further up the neck. Alternate swaps in colour chords (sus, add9, 7ths).',
            style: hand(14, height: 1.4, color: s.onFloorMuted),
          ),
          const SizedBox(height: 22),
          Row(
            children: [
              Expanded(
                child: Text('In $keyName', style: hand(20, weight: 750, informal: 45, color: s.onFloor)),
              ),
              TapeButton(
                expand: false,
                icon: playing ? Icons.stop_rounded : Icons.repeat_rounded,
                label: playing ? 'Stop' : 'Play loop',
                onPressed: playing ? _stop : _playLoop,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              for (final bpm in _tempos)
                MarkChip(
                  selected: bpm == _bpm,
                  semanticLabel: '$bpm beats per minute',
                  onTap: () => setState(() => _bpm = bpm), // next bar picks it up
                  child: Text('$bpm'),
                ),
              Text('bpm', style: hand(14, color: s.onFloorMuted)),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            'One bar each, strummed down, down-up, up-down-up. Loops until you stop it.',
            style: hand(14, height: 1.4, color: s.onFloorMuted),
          ),
          const SizedBox(height: 14),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: names.length,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              // Two columns on phones. In the wider tablet column, three, except
              // when two rows of two leave no orphan (four chords).
              crossAxisCount: MediaQuery.sizeOf(context).width >= kMaxContent + 40 && names.length != 4 ? 3 : 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 12,
              mainAxisExtent: rows + 104,
            ),
            itemBuilder: (context, i) => _ChordCard(
              name: names[i],
              meta: metas[i],
              voicing: metas[i] == null ? null : _voicingFor(metas[i]!),
              position: _position,
              sounding: _sounding == i,
              faded: false, // no greys on paper: only the sounding strip changes
              sounded: _sounded.contains(i),
              playToken: _playTokens[i] ?? 0,
              onPlay: () => setState(() => _playTokens[i] = (_playTokens[i] ?? 0) + 1),
            ),
          ),
        ],
      ),
    )));
  }
}

class _ChordCard extends StatelessWidget {
  final String name;
  final ChordMeta? meta;
  final ChordVoicing? voicing;
  final int position;
  final bool sounding;
  final bool faded;
  final bool sounded;
  final int playToken;
  final VoidCallback onPlay;

  const _ChordCard({
    required this.name,
    required this.meta,
    required this.voicing,
    required this.position,
    required this.sounding,
    required this.faded,
    required this.sounded,
    required this.playToken,
    required this.onPlay,
  });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final v = voicing;
    return Semantics(
      label: '${spokenChord(name)}${sounding ? ', playing' : ''}${sounded ? ', played' : ''}',
      container: true,
      child: PaperStrip(
        seed: seedOf(name),
        lifted: sounding,
        faded: faded,
        taped: sounding,
        padding: const EdgeInsets.fromLTRB(8, 10, 8, 4),
        onTap: () => showChordSheet(context, name, position: position),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ChordLabel(name, size: 24, color: s.ink),
                if (sounded) ...[
                  const SizedBox(width: 6),
                  Icon(Icons.check_rounded, size: 20, color: s.red, semanticLabel: 'played'),
                ],
              ],
            ),
            const SizedBox(height: 6),
            Expanded(
              child: v == null
                  ? Center(child: Text('No shape yet', style: hand(14, color: s.ink)))
                  : Center(
                      child: HandChordDiagram(
                        voicing: v,
                        stringCount: meta!.stringCount,
                        seedKey: '$name$position',
                        playToken: playToken,
                      ),
                    ),
            ),
            if (v != null)
              IconButton(
                tooltip: 'Play ${displayChord(name)}',
                icon: Icon(Icons.play_circle_outline_rounded, color: s.ink, size: 30),
                onPressed: () {
                  onPlay();
                  playWithFeedback(context, v.frets, v.baseFret);
                },
              ),
          ],
        ),
      ),
    );
  }
}
