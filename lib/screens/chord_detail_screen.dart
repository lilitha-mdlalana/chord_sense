import 'package:flutter/material.dart';
import 'package:chord_sense/theme/stage.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/widgets/chord_view.dart';

class ChordDetailScreen extends StatefulWidget {
  final ChordMeta chord;
  final int initialPosition;

  const ChordDetailScreen({super.key, required this.chord, this.initialPosition = 0});

  @override
  State<ChordDetailScreen> createState() => _ChordDetailScreenState();
}

class _ChordDetailScreenState extends State<ChordDetailScreen> {
  late int _position = widget.initialPosition;
  int _play = 0;

  @override
  Widget build(BuildContext context) {
    final chord = widget.chord;
    // Builder: measure padding and columns inside the column, not the screen.
    return ColumnPage(child: Builder(builder: (context) => Scaffold(
      appBar: AppBar(title: Text(displayChord(chord.name))),
      body: ListView(
        padding: pagePadding(context, 8, 0),
        children: [
          ChordStrip(
            chord: chord,
            position: _position,
            onPosition: (p) => setState(() => _position = p),
            playToken: _play,
          ),
          const SizedBox(height: 18),
          ChordActions(chord: chord, position: _position, onPlayed: () => setState(() => _play++)),
          ChordContext(chord: chord),
        ],
      ),
    )));
  }
}
