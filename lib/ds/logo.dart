import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'tokens.dart';

/// The Qolqanat mark: a white ring with a green leaf for the tail of the
/// "Q". The same geometry is used for the launcher icon
/// (tool/make_icons.py), on a 1024 grid.
class QLogoMark extends StatelessWidget {
  const QLogoMark({super.key, this.size = 44, this.background = true});
  final double size;

  /// Draws the forest rounded square behind the mark.
  final bool background;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Qolqanat',
    image: true,
    child: SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: _MarkPainter(background)),
    ),
  );
}

/// Mark plus the word "Qolqanat".
class QLogo extends StatelessWidget {
  const QLogo({super.key, this.size = 36, this.onDark = false});
  final double size;
  final bool onDark;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      QLogoMark(size: size),
      SizedBox(width: size * 0.3),
      Text(
        'Qolqanat',
        style: QType.titleM.copyWith(
          fontSize: size * 0.56,
          letterSpacing: -0.4,
          color: onDark ? Colors.white : QColors.light.forest,
        ),
      ),
    ],
  );
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.background);
  final bool background;

  static const forest = Color(0xFF123D2B);
  static const accent = Color(0xFF43A879);

  /// Leaf from [a] to [b] with half-width [w], in 1024-grid units.
  static Path leaf(Offset a, Offset b, double w) {
    final mid = Offset((a.dx + b.dx) / 2, (a.dy + b.dy) / 2);
    final d = b - a;
    final len = d.distance;
    final n = Offset(-d.dy / len, d.dx / len) * (w * 2);
    return Path()
      ..moveTo(a.dx, a.dy)
      ..quadraticBezierTo(mid.dx + n.dx, mid.dy + n.dy, b.dx, b.dy)
      ..quadraticBezierTo(mid.dx - n.dx, mid.dy - n.dy, a.dx, a.dy)
      ..close();
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 1024;
    canvas.scale(s);
    if (background) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(0, 0, 1024, 1024), const Radius.circular(232)),
        Paint()..color = forest,
      );
    }
    const center = Offset(492, 482);
    canvas.drawCircle(
      center,
      226,
      Paint()
        ..color = background ? Colors.white : forest
        ..style = PaintingStyle.stroke
        ..strokeWidth = 96,
    );
    const a = Offset(560, 556);
    final angle = math.pi / 4;
    final b = a + Offset(math.cos(angle), math.sin(angle)) * 330;
    if (background) {
      // Gap around the leaf so it reads as cutting through the ring.
      canvas.drawPath(
        leaf(a, b, 54),
        Paint()
          ..color = forest
          ..style = PaintingStyle.stroke
          ..strokeWidth = 44
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawPath(leaf(a, b, 54), Paint()..color = accent);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.background != background;
}
