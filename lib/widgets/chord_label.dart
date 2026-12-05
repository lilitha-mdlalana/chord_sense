import 'package:flutter/material.dart';
import 'package:chord_sense/services/chord_names.dart';
import 'package:chord_sense/theme/stage.dart';

/// A chord name lettered in marker: 'B♭m7' with a hand-drawn ♭.
///
/// The marker face has no ♭/♯ glyphs, so accidentals are drawn as marker
/// strokes sized to the letter. Reads to screen readers as 'B flat minor seven'.
class ChordLabel extends StatelessWidget {
  final String name; // library or display name
  final double size;
  final Color? color;
  final bool marker;

  const ChordLabel(this.name, {super.key, this.size = 28, this.color, this.marker = true});

  @override
  Widget build(BuildContext context) {
    final p = chordParts(name);
    final c = color ?? DefaultTextStyle.of(context).style.color ?? Stage.of(context).ink;
    final style = marker
        ? TextStyle(fontFamily: kMarker, fontSize: size, color: c, height: 1.1)
        : hand(size, weight: 750, informal: 40, color: c, height: 1.15);
    // Suffixes stay in the hand face: the marker's 'm' reads as 'M' and its '5' as 's'.
    final suffixStyle = hand(size * (p.suffix.length > 3 ? .56 : .66), weight: 800, informal: 60, color: c, height: 1.1);

    return Semantics(
      label: spokenChord(name),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.baseline,
        textBaseline: TextBaseline.alphabetic,
        children: [
          Text(p.letter, style: style),
          if (p.accidental.isNotEmpty)
            Padding(
              padding: EdgeInsets.only(left: size * .02, right: size * .03),
              child: SizedBox(
                width: size * .34,
                height: size * .78,
                child: CustomPaint(
                  painter: _AccidentalPainter(p.accidental == 'b', c, size),
                ),
              ),
            ),
          if (p.suffix.isNotEmpty)
            Text.rich(handSpan(p.suffix, suffixStyle)),
        ],
      ),
    );
  }
}

class _AccidentalPainter extends CustomPainter {
  final bool flat;
  final Color color;
  final double fontSize;
  _AccidentalPainter(this.flat, this.color, this.fontSize);

  @override
  void paint(Canvas canvas, Size s) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = (fontSize * .075).clamp(1.6, 7)
      ..strokeCap = StrokeCap.round;
    final w = s.width, h = s.height;
    if (flat) {
      // Stem, then a rounded belly, drawn like a quick marker flat.
      canvas.drawPath(
        Path()
          ..moveTo(w * .28, h * .02)
          ..quadraticBezierTo(w * .24, h * .55, w * .26, h * .98),
        p,
      );
      canvas.drawPath(
        Path()
          ..moveTo(w * .27, h * .62)
          ..cubicTo(w * .70, h * .40, w * 1.02, h * .62, w * .76, h * .80)
          ..quadraticBezierTo(w * .55, h * .94, w * .27, h * .97),
        p,
      );
    } else {
      // Two slanted stems and two rising bars.
      canvas.drawLine(Offset(w * .36, h * .08), Offset(w * .30, h * .96), p);
      canvas.drawLine(Offset(w * .72, h * .02), Offset(w * .66, h * .90), p);
      canvas.drawLine(Offset(w * .06, h * .42), Offset(w * .98, h * .30), p);
      canvas.drawLine(Offset(w * .02, h * .72), Offset(w * .94, h * .60), p);
    }
  }

  @override
  bool shouldRepaint(_AccidentalPainter o) => o.flat != flat || o.color != color;
}

/// Hand-face text with each '9' set in the marker face: Shantell Sans draws
/// 9 with a straight tail that reads as 'q' in chord names (B9, add9).
TextSpan handSpan(String text, TextStyle style) {
  if (!text.contains('9')) return TextSpan(text: text, style: style);
  final nine = style.copyWith(fontFamily: kMarker, fontVariations: const [], fontWeight: FontWeight.normal);
  return TextSpan(children: [
    for (final part in text.split(RegExp(r'(?=9)|(?<=9)')))
      TextSpan(text: part, style: part == '9' ? nine : style),
  ]);
}
