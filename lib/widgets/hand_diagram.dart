import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chord_sense/models/chord_data.dart';
import 'package:chord_sense/theme/stage.dart';

/// Every diagram in the app is drawn at this one scale, so shapes compare
/// across screens.
const double kStringGap = 24;
const double kFretGap = 30;
const double _sideMargin = 14; // room for the base-fret number
const double _topMargin = 22; // room for open / muted marks
const double _bottomMargin = 18; // finger numbers

/// A chord shape drawn in marker: wobbly strings and frets, small ink dots,
/// red X for muted strings, open rings, a barre stroke, finger numbers under
/// the strings. Strings vibrate briefly when [playToken] changes.
class HandChordDiagram extends StatefulWidget {
  final ChordVoicing voicing;
  final int stringCount;
  final String seedKey; // stable wobble per chord
  final int playToken;
  final String? semanticLabel;

  const HandChordDiagram({
    super.key,
    required this.voicing,
    this.stringCount = 6,
    required this.seedKey,
    this.playToken = 0,
    this.semanticLabel,
  });

  static Size sizeFor(ChordVoicing v, {int stringCount = 6}) {
    final rows = _rows(v);
    return Size(
      _sideMargin * 2 + kStringGap * (stringCount - 1),
      _topMargin + kFretGap * rows + _bottomMargin,
    );
  }

  static int _rows(ChordVoicing v) {
    final frets = _parse(v.frets);
    final maxF = frets.fold<int>(0, (a, b) => max(a, b));
    return max(4, maxF);
  }

  @override
  State<HandChordDiagram> createState() => _HandChordDiagramState();
}

List<int> _parse(String s) =>
    s.trim().split(RegExp(r'\s+')).map((e) => int.tryParse(e) ?? -1).toList();

class _HandChordDiagramState extends State<HandChordDiagram> with SingleTickerProviderStateMixin {
  late final AnimationController _ring =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 1400));

  @override
  void didUpdateWidget(HandChordDiagram old) {
    super.didUpdateWidget(old);
    if (old.playToken != widget.playToken && !MediaQuery.of(context).disableAnimations) {
      _ring.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _ring.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final size = HandChordDiagram.sizeFor(widget.voicing, stringCount: widget.stringCount);
    return Semantics(
      label: widget.semanticLabel ?? _describe(widget.voicing),
      image: true,
      excludeSemantics: true,
      child: AnimatedBuilder(
        animation: _ring,
        builder: (context, _) => CustomPaint(
          size: size,
          painter: _DiagramPainter(
            voicing: widget.voicing,
            strings: widget.stringCount,
            seed: _seed(widget.seedKey),
            ink: s.ink,
            red: s.red,
            ring: _ring.isAnimating ? _ring.value : 1,
          ),
        ),
      ),
    );
  }

  int _seed(String k) => k.codeUnits.fold(11, (a, c) => (a * 31 + c) & 0xffffff);

  String _describe(ChordVoicing v) {
    const names = ['low E', 'A', 'D', 'G', 'B', 'high E'];
    final f = _parse(v.frets);
    final parts = <String>[];
    for (var i = 0; i < f.length && i < names.length; i++) {
      final fr = f[i];
      parts.add(fr < 0 ? '${names[i]} muted' : fr == 0 ? '${names[i]} open' : '${names[i]} fret ${fr + v.baseFret - 1}');
    }
    return 'Chord shape: ${parts.join(', ')}';
  }
}

class _DiagramPainter extends CustomPainter {
  final ChordVoicing voicing;
  final int strings;
  final int seed;
  final Color ink;
  final Color red;
  final double ring; // 0 → just struck, 1 → still

  _DiagramPainter({
    required this.voicing,
    required this.strings,
    required this.seed,
    required this.ink,
    required this.red,
    required this.ring,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final r = Random(seed);
    double j([double a = 1.3]) => (r.nextDouble() - .5) * 2 * a;

    final frets = _parse(voicing.frets);
    final fingers = _parse(voicing.fingers);
    final rows = HandChordDiagram._rows(voicing);
    final left = _sideMargin;
    final top = _topMargin;
    final width = kStringGap * (strings - 1);
    final bottom = top + kFretGap * rows;

    final line = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = 2;

    // Fret lines (the nut is a heavy stroke when the shape starts at fret 1).
    for (var row = 0; row <= rows; row++) {
      final y = top + row * kFretGap;
      final p = Path()
        ..moveTo(left + j(), y + j())
        ..quadraticBezierTo(left + width / 2 + j(3), y + j(2), left + width + j(), y + j());
      canvas.drawPath(p, row == 0 && voicing.baseFret == 1 ? (Paint.from(line)..strokeWidth = 6) : line);
    }

    // Strings; sounded ones shiver while ringing.
    final amp = (1 - ring) * 3.2;
    for (var i = 0; i < strings; i++) {
      final x = left + i * kStringGap;
      final sounded = i < frets.length && frets[i] >= 0;
      final startX = j(.8), ctrlX = j(1.6), endX = j(.8); // same draws every frame
      final p = Path()..moveTo(x + startX, top);
      if (sounded && amp > 0.05) {
        const steps = 14;
        for (var k = 1; k <= steps; k++) {
          final t = k / steps;
          final wob = sin(t * pi) * sin(ring * 60 + i * 1.7) * amp;
          p.lineTo(x + wob, top + (bottom - top) * t);
        }
      } else {
        p.quadraticBezierTo(x + ctrlX, (top + bottom) / 2, x + endX, bottom);
      }
      canvas.drawPath(p, line);
    }

    // Base fret number for shapes up the neck.
    if (voicing.baseFret > 1) {
      final tp = TextPainter(
        text: TextSpan(text: '${voicing.baseFret}', style: hand(13, weight: 700, color: ink)),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, Offset(left - tp.width - 8, top + kFretGap / 2 - tp.height / 2));
    }

    // Barre: same finger across several strings on the same fret.
    final barres = <int, List<int>>{}; // finger → string indexes
    for (var i = 0; i < frets.length && i < fingers.length; i++) {
      if (frets[i] > 0 && fingers[i] > 0) barres.putIfAbsent(fingers[i], () => []).add(i);
    }
    final dotR = kStringGap * .26; // small ink dots
    final dot = Paint()..color = ink;
    barres.forEach((finger, idx) {
      if (idx.length < 2) return;
      final f = frets[idx.first];
      if (!idx.every((i) => frets[i] == f)) return;
      final y = top + (f - .5) * kFretGap;
      canvas.drawLine(
        Offset(left + idx.first * kStringGap + j(.6), y + j(.6)),
        Offset(left + idx.last * kStringGap + j(.6), y + j(.6)),
        Paint()
          ..color = ink
          ..strokeWidth = dotR * 1.7
          ..strokeCap = StrokeCap.round,
      );
    });

    final mark = Paint.from(line)..strokeWidth = 2.2;
    for (var i = 0; i < strings && i < frets.length; i++) {
      final x = left + i * kStringGap;
      final f = frets[i];
      if (f < 0) {
        final m = Paint.from(mark)..color = red;
        final y = top - 12;
        canvas.drawLine(Offset(x - 5 + j(.6), y - 5), Offset(x + 5, y + 5 + j(.6)), m);
        canvas.drawLine(Offset(x + 5 + j(.6), y - 5), Offset(x - 5, y + 5 + j(.6)), m);
      } else if (f == 0) {
        canvas.drawCircle(Offset(x + j(.5), top - 12 + j(.5)), 5, mark);
      } else {
        canvas.drawCircle(Offset(x + j(.7), top + (f - .5) * kFretGap + j(.7)), dotR, dot);
      }
      // Finger number under each fretted string.
      if (i < fingers.length && fingers[i] > 0 && f > 0) {
        final tp = TextPainter(
          text: TextSpan(text: '${fingers[i]}', style: hand(11.5, weight: 600, color: ink)),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, bottom + 3));
      }
    }
  }

  @override
  bool shouldRepaint(_DiagramPainter o) =>
      o.ring != ring || o.voicing != voicing || o.seed != seed || o.ink != ink;
}
