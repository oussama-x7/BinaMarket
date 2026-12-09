import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/localization/locale_cubit.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class WelcomeScreen extends StatefulWidget {
  final VoidCallback onGetStarted;
  final VoidCallback onLogin;

  const WelcomeScreen({
    super.key,
    required this.onGetStarted,
    required this.onLogin,
  });

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen> {
  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final activeLangCode = context.watch<LocaleCubit>().state.languageCode;

    return Scaffold(
      backgroundColor: AppColors.plaster,
      body: Stack(
        children: [
          // Faint Casbah Terrace Skyline at bottom
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            height: 170,
            child: IgnorePointer(
              child: Opacity(
                opacity: 0.14,
                child: CustomPaint(
                  painter: const _CasbahSkylinePainter(),
                  size: const Size(double.infinity, 170),
                ),
              ),
            ),
          ),

          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  // Top bar: Logo + Language pills
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.asset(
                              'assets/data/images/logo.png',
                              width: 32,
                              height: 32,
                              fit: BoxFit.contain,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.appTitle,
                            style: textTheme.titleLarge?.copyWith(
                              color: AppColors.mineral,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: AppColors.plasterGray),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.04),
                              blurRadius: 4,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            ('fr', 'FR'),
                            ('ar', 'عربية'),
                            ('en', 'EN'),
                          ].map((entry) {
                            final (code, label) = entry;
                            final active = activeLangCode == code;
                            return GestureDetector(
                              onTap: () =>
                                  context.read<LocaleCubit>().setLocale(code),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: active
                                      ? AppColors.terracotta
                                      : Colors.transparent,
                                  borderRadius: BorderRadius.circular(999),
                                ),
                                child: Text(
                                  label,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: active
                                        ? AppColors.white
                                        : AppColors.mineral.withValues(
                                            alpha: 0.7,
                                          ),
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    ],
                  ),

                  // Center: The Casbah Doorway Illustration + Headline
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CustomPaint(
                        size: const Size(36, 36),
                        painter: const _ZelligeStarPainter(),
                      ),
                      const SizedBox(height: 10),
                      // Casbah Arch Door
                      Container(
                        width: 184,
                        height: 224,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: AppColors.ochre,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(96),
                            bottom: Radius.circular(8),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.12),
                              blurRadius: 12,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Container(
                          decoration: const BoxDecoration(
                            color: AppColors.casbah,
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(90),
                              bottom: Radius.circular(4),
                            ),
                          ),
                          child: Column(
                            children: [
                              SizedBox(
                                height: 78,
                                width: double.infinity,
                                child: CustomPaint(
                                  painter: const _DoorFanlightPainter(),
                                ),
                              ),
                              Container(
                                height: 1,
                                color: AppColors.ochre.withValues(alpha: 0.4),
                              ),
                              Expanded(
                                child: Stack(
                                  children: [
                                    Center(
                                      child: Container(
                                        width: 2,
                                        color: const Color(0xFF164A85),
                                      ),
                                    ),
                                    Row(
                                      children: [
                                        Expanded(child: _doorLeaf()),
                                        Expanded(child: _doorLeaf()),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              Container(
                                height: 8,
                                color: const Color(0xFF164A85),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      CustomPaint(
                        size: const Size(96, 10),
                        painter: const _ZigzagPainter(color: AppColors.ochre),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        l10n.welcomeHeadline,
                        textAlign: TextAlign.center,
                        style: textTheme.headlineLarge?.copyWith(
                          color: AppColors.mineral,
                          fontSize: 26,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        l10n.welcomeSubtitle,
                        textAlign: TextAlign.center,
                        style: textTheme.bodyMedium?.copyWith(
                          color: AppColors.mineral.withValues(alpha: 0.78),
                        ),
                      ),
                    ],
                  ),

                  // Bottom CTA Buttons
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(
                        height: 48,
                        child: FilledButton(
                          onPressed: widget.onGetStarted,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.terracotta,
                            foregroundColor: AppColors.white,
                            shape: const StadiumBorder(),
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.welcomeGetStarted,
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Icon(Icons.arrow_forward, size: 18),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 48,
                        child: OutlinedButton(
                          onPressed: widget.onLogin,
                          style: OutlinedButton.styleFrom(
                            backgroundColor: AppColors.white,
                            foregroundColor: AppColors.casbah,
                            side: const BorderSide(color: AppColors.casbah),
                            shape: const StadiumBorder(),
                          ),
                          child: Text(
                            l10n.welcomeSignIn,
                            style: textTheme.labelLarge?.copyWith(
                              color: AppColors.casbah,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 6),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _doorLeaf() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _stud(),
        _stud(),
        _stud(),
        Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.ochre, width: 2),
          ),
          child: Center(
            child: Container(
              width: 5,
              height: 5,
              decoration: const BoxDecoration(
                color: AppColors.ochre,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _stud() {
    return Container(
      width: 9,
      height: 9,
      decoration: BoxDecoration(
        color: AppColors.ochre,
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFF164A85), width: 1),
      ),
    );
  }
}

class _ZelligeStarPainter extends CustomPainter {
  const _ZelligeStarPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = AppColors.terracotta;
    final center = Offset(size.width / 2, size.height / 2);
    final outer = size.width / 2;
    final inner = outer * 0.42;
    final path = Path();
    for (int i = 0; i < 16; i++) {
      final r = i.isEven ? outer : inner;
      final a = (i * math.pi / 8) - math.pi / 2;
      final pt = Offset(center.dx + r * math.cos(a), center.dy + r * math.sin(a));
      if (i == 0) {
        path.moveTo(pt.dx, pt.dy);
      } else {
        path.lineTo(pt.dx, pt.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
    canvas.drawCircle(center, 3.5, Paint()..color = AppColors.ochre);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _DoorFanlightPainter extends CustomPainter {
  const _DoorFanlightPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final linePaint = Paint()
      ..color = const Color(0xFF164A85)
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;

    final bottomCenter = Offset(size.width / 2, size.height);
    canvas.drawLine(bottomCenter, Offset(size.width / 2, 10), linePaint);
    canvas.drawLine(bottomCenter, Offset(size.width * 0.22, 32), linePaint);
    canvas.drawLine(bottomCenter, Offset(size.width * 0.78, 32), linePaint);
    canvas.drawCircle(bottomCenter, 12, Paint()..color = const Color(0xFF164A85));
    canvas.drawCircle(bottomCenter, 5, Paint()..color = AppColors.ochre);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ZigzagPainter extends CustomPainter {
  final Color color;
  const _ZigzagPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(0, size.height * 0.8);
    const step = 12.0;
    bool up = true;
    for (double x = step; x <= size.width; x += step) {
      path.lineTo(x, up ? 2 : size.height * 0.8);
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _CasbahSkylinePainter extends CustomPainter {
  const _CasbahSkylinePainter();

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(0, size.height * 0.72)
      ..lineTo(size.width * 0.12, size.height * 0.72)
      ..lineTo(size.width * 0.12, size.height * 0.6)
      ..lineTo(size.width * 0.28, size.height * 0.6)
      ..lineTo(size.width * 0.28, size.height * 0.5)
      ..lineTo(size.width * 0.45, size.height * 0.5)
      ..lineTo(size.width * 0.45, size.height * 0.64)
      ..lineTo(size.width * 0.66, size.height * 0.64)
      ..lineTo(size.width * 0.66, size.height * 0.46)
      ..lineTo(size.width * 0.82, size.height * 0.46)
      ..lineTo(size.width * 0.82, size.height * 0.68)
      ..lineTo(size.width, size.height * 0.68)
      ..lineTo(size.width, size.height)
      ..close();

    canvas.drawPath(path, Paint()..color = AppColors.ochre);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
