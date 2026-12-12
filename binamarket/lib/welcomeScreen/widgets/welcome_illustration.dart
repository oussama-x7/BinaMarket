import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

/// Construction scene drawn entirely with Flutter shapes (no external assets).
///
/// [ambient] is a looping 0..1 animation supplied by the parent; it drives the
/// sun, clouds, swinging crane load and floating badges. It is owned (and
/// disposed) by the parent.
class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({super.key, required this.ambient});

  final Animation<double> ambient;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final double shortestSide =
              math.min(constraints.maxWidth, constraints.maxHeight);
          final double side = shortestSide.isFinite ? shortestSide : 320;
          final double badgeSize = (side * 0.14).clamp(34.0, 52.0).toDouble();

          return Center(
            child: SizedBox.square(
              dimension: side,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: _ConstructionScenePainter(ambient),
                      ),
                    ),
                  ),
                  Align(
                    alignment: const AlignmentDirectional(-0.96, 0.02),
                    child: _FloatingBadge(
                      animation: ambient,
                      icon: Icons.engineering_rounded,
                      iconColor: AppColors.primary,
                      size: badgeSize,
                      phase: 0,
                    ),
                  ),
                  Align(
                    alignment: const AlignmentDirectional(0.96, 0.4),
                    child: _FloatingBadge(
                      animation: ambient,
                      icon: Icons.local_shipping_rounded,
                      iconColor: AppColors.navy,
                      size: badgeSize,
                      phase: math.pi,
                    ),
                  ),
                  Align(
                    alignment: const AlignmentDirectional(0.9, -0.55),
                    child: _FloatingBadge(
                      animation: ambient,
                      icon: Icons.verified_rounded,
                      iconColor: AppColors.gold,
                      size: badgeSize,
                      phase: math.pi / 2,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({
    required this.animation,
    required this.icon,
    required this.iconColor,
    required this.size,
    required this.phase,
  });

  final Animation<double> animation;
  final IconData icon;
  final Color iconColor;
  final double size;
  final double phase;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final double dy =
            math.sin(animation.value * 2 * math.pi * 2 + phase) * 4;
        return Transform.translate(offset: Offset(0, dy), child: child);
      },
      child: DecoratedBox(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.shadow,
              blurRadius: 16,
              offset: Offset(0, 6),
            ),
          ],
        ),
        child: SizedBox.square(
          dimension: size,
          child: Center(
            child: Icon(icon, size: size * 0.52, color: iconColor),
          ),
        ),
      ),
    );
  }
}

/// Paints the scene in a 400 x 400 design space, scaled to the widget size.
class _ConstructionScenePainter extends CustomPainter {
  _ConstructionScenePainter(this.ambient) : super(repaint: ambient);

  final Animation<double> ambient;

  static const double _designSize = 400;
  static const double _groundY = 330;

  // Building under construction.
  static const double _buildingLeft = 96;
  static const double _buildingWidth = 140;
  static const double _floorHeight = 42;
  static const int _floorCount = 3;
  static const int _builtFloors = 2;

  // Tower crane.
  static const double _mastLeft = 270;
  static const double _mastRight = 286;
  static const double _jibY = 94;
  static const double _trolleyX = 170;

  @override
  void paint(Canvas canvas, Size size) {
    final double phase = ambient.value * 2 * math.pi;

    canvas.save();
    canvas.scale(size.width / _designSize);

    // Decorative gold outline around the arch.
    canvas.drawPath(
      _archPath(inflate: 12),
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..color = AppColors.gold.withValues(alpha: 0.7),
    );

    canvas.save();
    canvas.clipPath(_archPath());
    _paintBackdrop(canvas, phase);
    _paintSkyline(canvas);
    _paintBuilding(canvas);
    _paintCrane(canvas, phase);
    _paintGround(canvas);
    canvas.restore();

    canvas.restore();
  }

  /// Arch outline (open at the bottom; fill and clip close it implicitly).
  Path _archPath({double inflate = 0}) {
    final double left = 48 - inflate;
    final double right = 352 + inflate;
    final double top = 28 - inflate;
    final double radius = (right - left) / 2;

    return Path()
      ..moveTo(left, 388)
      ..lineTo(left, top + radius)
      ..arcToPoint(Offset(right, top + radius), radius: Radius.circular(radius))
      ..lineTo(right, 388);
  }

  void _paintBackdrop(Canvas canvas, double phase) {
    canvas.drawRect(
      const Rect.fromLTWH(0, 0, _designSize, _designSize),
      Paint()..color = AppColors.beige,
    );

    // Sun with a softly pulsing halo.
    final double pulse = 1 + 0.06 * math.sin(phase);
    canvas.drawCircle(
      const Offset(96, 134),
      40 * pulse,
      Paint()..color = AppColors.gold.withValues(alpha: 0.18),
    );
    canvas.drawCircle(
      const Offset(96, 134),
      22,
      Paint()..color = AppColors.gold,
    );

    // Drifting clouds.
    final Paint cloud = Paint()..color = AppColors.surface.withValues(alpha: 0.9);
    _drawCloud(canvas, Offset(214 + math.sin(phase) * 10, 52), 1.0, cloud);
    _drawCloud(canvas, Offset(128 - math.sin(phase) * 8, 74), 0.8, cloud);
  }

  void _drawCloud(Canvas canvas, Offset center, double scale, Paint paint) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center,
          width: 60 * scale,
          height: 16 * scale,
        ),
        Radius.circular(8 * scale),
      ),
      paint,
    );
    canvas.drawCircle(center + Offset(-8 * scale, -8 * scale), 10 * scale, paint);
    canvas.drawCircle(center + Offset(10 * scale, -6 * scale), 8 * scale, paint);
  }

  void _paintSkyline(Canvas canvas) {
    final Paint paint = Paint()
      ..color = AppColors.navyLight.withValues(alpha: 0.13);

    const List<Rect> blocks = [
      Rect.fromLTWH(58, 266, 30, 64),
      Rect.fromLTWH(88, 292, 24, 38),
      Rect.fromLTWH(240, 286, 24, 44),
      Rect.fromLTWH(300, 262, 28, 68),
      Rect.fromLTWH(328, 290, 26, 40),
    ];
    for (final Rect block in blocks) {
      canvas.drawRect(block, paint);
    }
  }

  void _paintBuilding(Canvas canvas) {
    final Paint wall = Paint()..color = AppColors.surface;
    final Paint navy = Paint()..color = AppColors.navy;
    final Paint windowDark = Paint()..color = AppColors.navyLight;
    final Paint windowLit = Paint()..color = AppColors.gold;
    final Paint doorPaint = Paint()..color = AppColors.primary;

    for (int floor = 0; floor < _floorCount; floor++) {
      final double bottom = _groundY - floor * _floorHeight;
      final double top = bottom - _floorHeight;

      if (floor < _builtFloors) {
        canvas.drawRect(
          Rect.fromLTWH(_buildingLeft, top, _buildingWidth, _floorHeight),
          wall,
        );

        for (int i = 0; i < 3; i++) {
          final double x = _buildingLeft + 16 + i * 42;
          if (floor == 0 && i == 1) {
            // Arched door on the ground floor.
            canvas.drawRRect(
              RRect.fromLTRBAndCorners(
                x,
                bottom - 30,
                x + 24,
                bottom,
                topLeft: const Radius.circular(12),
                topRight: const Radius.circular(12),
              ),
              doorPaint,
            );
          } else {
            canvas.drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromLTWH(x, top + 12, 24, 17),
                const Radius.circular(3),
              ),
              (floor + i).isEven ? windowLit : windowDark,
            );
          }
        }
      } else {
        _paintSkeletonFloor(canvas, top, bottom, navy);
      }

      // Concrete slab on top of every floor.
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(_buildingLeft - 6, top - 5, _buildingWidth + 12, 6),
          const Radius.circular(2),
        ),
        navy,
      );
    }
  }

  /// Unfinished floor: columns, diagonal bracing and rebar sticking upwards.
  void _paintSkeletonFloor(
    Canvas canvas,
    double top,
    double bottom,
    Paint columnPaint,
  ) {
    final Paint brace = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.85)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final Paint rebar = Paint()
      ..color = AppColors.primaryDark
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;

    const double columnWidth = 6;
    const double spacing = (_buildingWidth - 12) / 3;
    final List<double> columnX = <double>[
      for (int i = 0; i < 4; i++) _buildingLeft + 3 + i * spacing,
    ];

    for (final double x in columnX) {
      canvas.drawRect(
        Rect.fromLTWH(x, top, columnWidth, _floorHeight),
        columnPaint,
      );
      canvas.drawLine(
        Offset(x + columnWidth / 2, top - 5),
        Offset(x + columnWidth / 2, top - 15),
        rebar,
      );
    }

    for (int i = 0; i < 3; i++) {
      final bool leanRight = i.isEven;
      canvas.drawLine(
        Offset(columnX[i] + columnWidth / 2, leanRight ? bottom : top),
        Offset(columnX[i + 1] + columnWidth / 2, leanRight ? top : bottom),
        brace,
      );
    }
  }

  void _paintCrane(Canvas canvas, double phase) {
    final Paint chord = Paint()
      ..color = AppColors.primary
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final Paint lattice = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.85)
      ..strokeWidth = 1.5;
    final Paint tie = Paint()
      ..color = AppColors.primaryDark.withValues(alpha: 0.9)
      ..strokeWidth = 1.3;
    final Paint navy = Paint()..color = AppColors.navy;

    const double mastCenter = (_mastLeft + _mastRight) / 2;

    // Foot.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(_mastLeft - 8, _groundY - 6, 32, 6),
        const Radius.circular(2),
      ),
      navy,
    );

    // Mast: two chords with a zig-zag lattice.
    const double mastBottom = _groundY - 6;
    const int segments = 10;
    const double segmentHeight = (mastBottom - _jibY) / segments;
    canvas.drawLine(
      const Offset(_mastLeft, mastBottom),
      const Offset(_mastLeft, _jibY),
      chord,
    );
    canvas.drawLine(
      const Offset(_mastRight, mastBottom),
      const Offset(_mastRight, _jibY),
      chord,
    );
    for (int i = 0; i < segments; i++) {
      final double yBottom = mastBottom - i * segmentHeight;
      final double yTop = yBottom - segmentHeight;
      final bool leanRight = i.isEven;
      canvas.drawLine(
        Offset(leanRight ? _mastLeft : _mastRight, yBottom),
        Offset(leanRight ? _mastRight : _mastLeft, yTop),
        lattice,
      );
      canvas.drawLine(
        Offset(_mastLeft, yTop),
        Offset(_mastRight, yTop),
        lattice,
      );
    }

    // Jib and counter-jib.
    const double jibLeft = 112;
    const double jibRight = 312;
    const double jibTop = _jibY - 6;
    const double jibBottom = _jibY + 4;
    canvas.drawLine(
      const Offset(jibLeft, jibTop),
      const Offset(jibRight, jibTop),
      chord,
    );
    canvas.drawLine(
      const Offset(jibLeft, jibBottom),
      const Offset(jibRight, jibBottom),
      chord,
    );
    double x = jibLeft;
    bool down = true;
    while (x + 14 <= jibRight) {
      canvas.drawLine(
        Offset(x, down ? jibTop : jibBottom),
        Offset(x + 14, down ? jibBottom : jibTop),
        lattice,
      );
      x += 14;
      down = !down;
    }

    // Tower head and tie lines.
    const Offset apex = Offset(mastCenter, 62);
    canvas.drawLine(const Offset(mastCenter, _jibY), apex, chord);
    canvas.drawLine(apex, const Offset(jibLeft, jibTop), tie);
    canvas.drawLine(apex, const Offset(jibRight, jibTop), tie);

    // Counterweight.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(296, 100, 16, 18),
        const Radius.circular(2),
      ),
      navy,
    );

    // Operator cab.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(252, 100, 18, 14),
        const Radius.circular(3),
      ),
      Paint()..color = AppColors.gold,
    );
    canvas.drawRect(
      const Rect.fromLTWH(255, 103, 8, 6),
      Paint()..color = AppColors.surface,
    );

    // Trolley.
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(_trolleyX - 7, _jibY + 3, 14, 7),
        const Radius.circular(2),
      ),
      navy,
    );

    _paintSwingingLoad(canvas, phase);
  }

  /// Cable, hook and a pallet of bricks swinging gently from the trolley.
  void _paintSwingingLoad(Canvas canvas, double phase) {
    final Paint cable = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 1.5;
    final Paint hook = Paint()
      ..color = AppColors.navy
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8;
    final Paint navy = Paint()..color = AppColors.navy;

    canvas.save();
    canvas.translate(_trolleyX, _jibY + 10);
    canvas.rotate(math.sin(phase * 2) * 0.05);

    canvas.drawLine(Offset.zero, const Offset(0, 34), cable);
    canvas.drawCircle(const Offset(0, 37), 3, hook);
    canvas.drawLine(const Offset(0, 40), const Offset(-17, 50), cable);
    canvas.drawLine(const Offset(0, 40), const Offset(17, 50), cable);

    for (int row = 0; row < 2; row++) {
      for (int col = 0; col < 3; col++) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(-17 + col * 11.5, 50 + row * 10.5, 10.5, 10),
            const Radius.circular(1.5),
          ),
          Paint()
            ..color = (row + col).isEven
                ? AppColors.primary
                : AppColors.primaryLight,
        );
      }
    }
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-19, 71.5, 38, 4),
        const Radius.circular(1.5),
      ),
      navy,
    );

    canvas.restore();
  }

  void _paintGround(Canvas canvas) {
    canvas.drawRect(
      const Rect.fromLTWH(0, _groundY, _designSize, _designSize - _groundY),
      Paint()..color = AppColors.navy,
    );
    canvas.drawRect(
      const Rect.fromLTWH(0, _groundY, _designSize, 3),
      Paint()..color = AppColors.gold,
    );

    // Stack of bricks.
    _drawBrick(canvas, 52, 321, light: false);
    _drawBrick(canvas, 66, 321, light: true);
    _drawBrick(canvas, 80, 321, light: false);
    _drawBrick(canvas, 59, 312, light: true);
    _drawBrick(canvas, 73, 312, light: false);
    _drawBrick(canvas, 66, 303, light: false);

    // Pile of sand.
    final Path mound = Path()
      ..moveTo(312, _groundY)
      ..quadraticBezierTo(328, _groundY, 332, 306)
      ..quadraticBezierTo(338, _groundY, 354, _groundY)
      ..close();
    canvas.drawPath(mound, Paint()..color = AppColors.gold);
  }

  void _drawBrick(Canvas canvas, double x, double y, {required bool light}) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(x, y, 12, 9),
        const Radius.circular(1.5),
      ),
      Paint()..color = light ? AppColors.primaryLight : AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(covariant _ConstructionScenePainter oldDelegate) {
    return oldDelegate.ambient != ambient;
  }
}