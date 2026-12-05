// Renders the app icon: a hand-drawn eighth note on the stage floor.
// Run: flutter test test_capture/icon_test.dart --update-goldens
// Then: dart run flutter_launcher_icons
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

const floor = Color(0xFF17161A);
const paper = Color(0xFFF5F3EE);
const tape = Color(0xFFF2E640);

/// A marker-drawn eighth note. [scale] 1 fills the full 1024 canvas comfortably;
/// smaller keeps it inside Android's adaptive-icon safe zone.
class NotePainter extends CustomPainter {
  final bool background;
  final double scale;
  NotePainter({required this.background, required this.scale});

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = Random(11);
    double j(double a) => (rnd.nextDouble() * 2 - 1) * a;
    if (background) canvas.drawRect(Offset.zero & size, Paint()..color = floor);

    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(size.width / 1024 * scale);

    // --- A torn paper card, taped down, slightly off square ---------------
    canvas.save();
    canvas.rotate(-.05);
    const w = 600.0, h = 660.0;
    final card = Path();
    final pts = <Offset>[];
    void edge(Offset a, Offset b, int n, Offset normal) {
      for (var i = 0; i < n; i++) {
        final t = i / n;
        pts.add(Offset.lerp(a, b, t)! + normal * (i == 0 ? 0 : j(7)));
      }
    }
    const tl = Offset(-w / 2, -h / 2), tr = Offset(w / 2, -h / 2), br = Offset(w / 2, h / 2), bl = Offset(-w / 2, h / 2);
    edge(tl, tr, 26, const Offset(0, 1));
    edge(tr, br, 6, const Offset(1, 0));
    edge(br, bl, 26, const Offset(0, 1));
    edge(bl, tl, 6, const Offset(1, 0));
    card.addPolygon(pts, true);
    canvas.drawShadow(card, Colors.black, 18, false);
    canvas.drawPath(card, Paint()..color = paper);

    // Spike tape across the top edge.
    final tp = Path()
      ..moveTo(-120, -h / 2 - 44)
      ..lineTo(118, -h / 2 - 52)
      ..lineTo(106, -h / 2 - 30)
      ..lineTo(122, -h / 2 - 8)
      ..lineTo(110, -h / 2 + 14)
      ..lineTo(126, -h / 2 + 34)
      ..lineTo(-114, -h / 2 + 42)
      ..lineTo(-102, -h / 2 + 20)
      ..lineTo(-118, -h / 2 - 2)
      ..lineTo(-104, -h / 2 - 24)
      ..close();
    canvas.save();
    canvas.rotate(.04);
    canvas.drawPath(tp, Paint()..color = tape.withValues(alpha: .93));
    canvas.restore();

    // --- The note, in black marker ------------------------------------------
    final ink = Paint()
      ..color = const Color(0xFF121212)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.translate(-10, 40);

    // Head: outlined twice, then filled with zig-zag marker passes that
    // leave a few slivers of paper showing.
    canvas.save();
    canvas.translate(-70, 150);
    canvas.rotate(-.45);
    final head = Rect.fromCenter(center: Offset.zero, width: 196, height: 136);
    canvas.save();
    canvas.clipPath(Path()..addOval(head.inflate(6)));
    final zig = Path()..moveTo(-110, -80);
    for (var y = -80.0; y < 80; y += 22) {
      zig.lineTo(110 + j(10), y + 9 + j(3));
      zig.lineTo(-110 + j(10), y + 20 + j(3));
    }
    canvas.drawPath(zig, ink..strokeWidth = 20);
    canvas.restore();
    for (var k = 0; k < 2; k++) {
      canvas.drawArc(head.inflate(2 + j(4)).shift(Offset(j(4), j(4))), -1.2 + j(.3), 2 * pi - .15, false,
          ink..strokeWidth = 13 + j(2));
    }
    canvas.restore();

    // Stem: a bowed stroke, traced twice a hair apart.
    for (var k = 0; k < 2; k++) {
      final stem = Path()
        ..moveTo(23 + j(3), 128)
        ..cubicTo(30 + j(4), 20, 16 + j(4), -110, 26 + j(3), -232);
      canvas.drawPath(stem, ink..strokeWidth = 20 - k * 6);
    }
    // Flag: a loose hook, also traced twice.
    for (var k = 0; k < 2; k++) {
      final flag = Path()
        ..moveTo(26, -228)
        ..cubicTo(58 + j(6), -180 + j(6), 172 + j(8), -170 + j(8), 160 + j(6), -62 + j(6))
        ..cubicTo(155, -30, 136 + j(4), -12, 116 + j(4), 0);
      canvas.drawPath(flag, ink..strokeWidth = 20 - k * 7);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

Future<void> _render(WidgetTester t, String path, {required bool background, required double scale}) async {
  t.view.physicalSize = const Size(1024, 1024);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(RepaintBoundary(
    child: CustomPaint(size: const Size(1024, 1024), painter: NotePainter(background: background, scale: scale)),
  ));
  await expectLater(find.byType(RepaintBoundary).first, matchesGoldenFile(path));
}

void main() {
  // iOS / legacy: full-bleed floor, note large.
  testWidgets('icon full', (t) => _render(t, '../assets/app_icon_1024_noalpha.png', background: true, scale: 1.08));
  // Android adaptive foreground: transparent, note inside the 66% safe zone.
  testWidgets('icon foreground', (t) => _render(t, '../assets/app_icon_1024.png', background: false, scale: .74));
}
