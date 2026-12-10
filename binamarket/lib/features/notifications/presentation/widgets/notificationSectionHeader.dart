import 'package:flutter/material.dart';

class NotificationSectionHeader extends StatelessWidget {
  final String title;
  const NotificationSectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title.toUpperCase(),
            style: textTheme.labelMedium?.copyWith(
              color: const Color(0xFF825422),
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
            ),
          ),

          Opacity(
            opacity: 0.3,
            child: CustomPaint(
              size: const Size(64, 8),
              painter: const _SectionZigzagPainter(color: Color(0xFF825422)),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionZigzagPainter extends CustomPainter {
  final Color color;

  const _SectionZigzagPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(0, size.height * 0.6);
    const step = 16.0;
    bool up = true;
    for (double x = step / 2; x <= size.width; x += step / 2) {
      path.lineTo(x, up ? 0 : size.height * 0.6);
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _SectionZigzagPainter oldDelegate) =>
      oldDelegate.color != color;
}
