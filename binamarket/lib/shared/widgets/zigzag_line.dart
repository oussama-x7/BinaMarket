import 'package:flutter/material.dart';

/// The small zig-zag SVG separators of the cart page.
class ZigzagLine extends StatelessWidget {
  const ZigzagLine._({
    required this.size,
    required this.color,
    required this.points,
    required this.roundCaps,
  });

  /// 64x6 SVG under the page title (`text-secondary opacity-30`, round caps).
  factory ZigzagLine.header() => ZigzagLine._(
        size: const Size(64, 6),
        color: const Color(0x4D825422),
        roundCaps: true,
        points: [
          for (var i = 0; i <= 10; i++) Offset(i * 6.0, i.isEven ? 3.0 : 0.5),
          const Offset(64, 1.5),
        ],
      );

  /// 120x8 SVG before the empty-state preview (`opacity-25`, butt caps).
  factory ZigzagLine.footer() => ZigzagLine._(
        size: const Size(120, 8),
        color: const Color(0x40825422),
        roundCaps: false,
        points: [
          for (var i = 0; i <= 15; i++) Offset(i * 8.0, i.isEven ? 4.0 : 1.0),
        ],
      );

  final Size size;
  final Color color;
  final List<Offset> points;
  final bool roundCaps;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: ExcludeSemantics(
        child: SizedBox(
          width: size.width,
          height: size.height,
          child: CustomPaint(
            painter: _ZigzagLinePainter(points, color, roundCaps),
          ),
        ),
      ),
    );
  }
}

class _ZigzagLinePainter extends CustomPainter {
  const _ZigzagLinePainter(this.points, this.color, this.roundCaps);

  final List<Offset> points;
  final Color color;
  final bool roundCaps;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()..moveTo(points.first.dx, points.first.dy);
    for (final p in points.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5
        ..strokeCap = roundCaps ? StrokeCap.round : StrokeCap.butt,
    );
  }

  @override
  bool shouldRepaint(covariant _ZigzagLinePainter old) =>
      old.points != points || old.color != color || old.roundCaps != roundCaps;
}
