import 'dart:math';
import 'package:flutter/material.dart';
import 'package:chord_sense/theme/stage.dart';

/// Where tape holds a strip down.
enum TapeAt { none, corners, top, left }

/// A torn strip of printer paper on the stage floor.
///
/// [seed] keeps the torn edge and tilt stable for the same content.
/// [lifted] raises the strip (the chord that is sounding); [faded] lets it
/// recede behind a sounding neighbour. [taped] lays a fresh piece of tape
/// across the top: that is what "saved" looks like in this world.
class PaperStrip extends StatelessWidget {
  final Widget child;
  final int seed;
  final EdgeInsetsGeometry padding;
  final TapeAt tape;
  final bool taped;
  final bool lifted;
  final bool faded;
  final double tilt; // degrees; 0 for dense lists
  final VoidCallback? onTap;

  const PaperStrip({
    super.key,
    required this.child,
    this.seed = 0,
    this.padding = const EdgeInsets.fromLTRB(18, 18, 18, 16),
    this.tape = TapeAt.none,
    this.taped = false,
    this.lifted = false,
    this.faded = false,
    this.tilt = 0,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = Stage.of(context);
    final reduce = MediaQuery.of(context).disableAnimations;
    final dur = reduce ? Duration.zero : const Duration(milliseconds: 260);

    Widget paper = CustomPaint(
      painter: _ShadowPainter(seed, lifted),
      child: ClipPath(
        clipper: TornEdgeClipper(seed),
        child: Material(
          color: s.paper,
          child: InkWell(
            onTap: onTap,
            splashColor: s.tape.withValues(alpha: .35),
            highlightColor: s.tape.withValues(alpha: .18),
            child: Padding(
              padding: padding,
              child: DefaultTextStyle.merge(
                style: TextStyle(color: s.ink),
                child: IconTheme.merge(data: IconThemeData(color: s.ink), child: child),
              ),
            ),
          ),
        ),
      ),
    );

    final rnd = Random(seed * 31 + 7);
    final pieces = <Widget>[
      paper,
      if (tape == TapeAt.corners) ...[
        Positioned(top: -6, left: -14, child: TapePiece(angle: -0.32 - rnd.nextDouble() * .12, seed: seed)),
        Positioned(top: -6, right: -14, child: TapePiece(angle: 0.30 + rnd.nextDouble() * .12, seed: seed + 1)),
      ],
      if (tape == TapeAt.top)
        Positioned(top: -10, left: 0, right: 0, child: Center(child: TapePiece(angle: -.04 + rnd.nextDouble() * .08, seed: seed))),
      if (tape == TapeAt.left)
        Positioned(top: 0, bottom: 0, left: -10, child: Center(child: TapePiece(angle: 1.5 + rnd.nextDouble() * .1, seed: seed, length: 44))),
      // The "saved" tape: laid on when the strip is taped down.
      Positioned(
        top: -9,
        left: 0,
        right: 0,
        child: AnimatedOpacity(
          opacity: taped ? 1 : 0,
          duration: dur,
          curve: Curves.easeOutCubic,
          child: AnimatedScale(
            scale: taped ? 1 : 1.25,
            duration: dur,
            curve: Curves.easeOutCubic,
            child: Center(child: TapePiece(angle: .06, seed: seed + 5, length: 58, color: s.tape.withValues(alpha: .92))),
          ),
        ),
      ),
    ];

    return AnimatedOpacity(
      opacity: faded ? .45 : 1,
      duration: dur,
      curve: Curves.easeOutCubic,
      child: AnimatedScale(
        scale: lifted ? 1.035 : 1,
        duration: dur,
        curve: Curves.easeOutCubic,
        child: Transform.rotate(
          angle: tilt * pi / 180,
          child: Stack(clipBehavior: Clip.none, children: pieces),
        ),
      ),
    );
  }
}

/// A torn edge along top and bottom, slightly ragged sides.
class TornEdgeClipper extends CustomClipper<Path> {
  final int seed;
  TornEdgeClipper(this.seed);

  @override
  Path getClip(Size size) => tornPath(size, seed);

  @override
  bool shouldReclip(TornEdgeClipper old) => old.seed != seed;
}

Path tornPath(Size size, int seed) {
  final r = Random(seed);
  final w = size.width, h = size.height;
  final path = Path()..moveTo(0, r.nextDouble() * 3);
  // top edge, left → right
  for (double x = 0; x < w;) {
    x = min(w, x + 6 + r.nextDouble() * 10);
    path.lineTo(x, r.nextDouble() * 3.2);
  }
  // right side, gently ragged
  for (double y = 0; y < h;) {
    y = min(h, y + 18 + r.nextDouble() * 22);
    path.lineTo(w - r.nextDouble() * 1.6, y);
  }
  // bottom edge, right → left
  for (double x = w; x > 0;) {
    x = max(0, x - 6 - r.nextDouble() * 10);
    path.lineTo(x, h - r.nextDouble() * 3.2);
  }
  for (double y = h; y > 0;) {
    y = max(0, y - 18 - r.nextDouble() * 22);
    path.lineTo(r.nextDouble() * 1.6, y);
  }
  return path..close();
}

class _ShadowPainter extends CustomPainter {
  final int seed;
  final bool lifted;
  _ShadowPainter(this.seed, this.lifted);

  @override
  void paint(Canvas canvas, Size size) {
    final p = tornPath(size, seed).shift(Offset(0, lifted ? 7 : 2.5));
    canvas.drawPath(
      p,
      Paint()
        ..color = Colors.black.withValues(alpha: lifted ? .38 : .22)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, lifted ? 10 : 4),
    );
  }

  @override
  bool shouldRepaint(_ShadowPainter o) => o.seed != seed || o.lifted != lifted;
}

/// A short length of tape with torn, zig-zag ends. Masking tape by default;
/// pass the stage's tape yellow for spike tape (saved / selected).
class TapePiece extends StatelessWidget {
  final double angle; // radians
  final int seed;
  final double length;
  final Color? color;

  const TapePiece({super.key, this.angle = 0, this.seed = 0, this.length = 72, this.color});

  @override
  Widget build(BuildContext context) {
    final c = color ?? Stage.of(context).masking;
    return ExcludeSemantics(
      child: Transform.rotate(
        angle: angle,
        child: CustomPaint(size: Size(length, 22), painter: _TapePainter(c, seed)),
      ),
    );
  }
}

class _TapePainter extends CustomPainter {
  final Color color;
  final int seed;
  _TapePainter(this.color, this.seed);

  @override
  void paint(Canvas canvas, Size s) {
    final r = Random(seed);
    final path = Path()..moveTo(2, 0);
    path.lineTo(s.width - 2, 0);
    for (double y = 0; y < s.height;) {
      y = min(s.height, y + 3 + r.nextDouble() * 3);
      path.lineTo(s.width - (r.nextBool() ? 0 : 4), y);
    }
    path.lineTo(2, s.height);
    for (double y = s.height; y > 0;) {
      y = max(0, y - 3 - r.nextDouble() * 3);
      path.lineTo(r.nextBool() ? 0 : 4, y);
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
    // faint woven texture
    final weave = Paint()
      ..color = Colors.white.withValues(alpha: .12)
      ..strokeWidth = 1;
    for (double y = 4; y < s.height; y += 4) {
      canvas.drawLine(Offset(4, y), Offset(s.width - 4, y), weave);
    }
  }

  @override
  bool shouldRepaint(_TapePainter o) => o.color != color || o.seed != seed;
}

/// Stable seed from a string (chord name, progression id).
int seedOf(String s) {
  var h = 17;
  for (final c in s.codeUnits) {
    h = (h * 31 + c) & 0x3fffffff;
  }
  return h;
}
