import 'dart:io';

import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class PersonalInfoHeader extends StatelessWidget {
  final String initials;
  final String fullName;
  final String statusLabel;
  final File? profileImage;
  final VoidCallback onPickImage;

  const PersonalInfoHeader({
    super.key,
    required this.initials,
    required this.fullName,
    required this.statusLabel,
    this.profileImage,
    required this.onPickImage,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            AppColors.surfaceHigh.withValues(alpha: 0.8),
            AppColors.surfaceContainer.withValues(alpha: 0.5),
            AppColors.surface,
          ],
        ),
      ),
      child: ClipRect(
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Subtle star watermark in top-right
            Positioned(
              top: -40,
              right: -40,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.04,
                  child: CustomPaint(
                    size: const Size(190, 190),
                    painter: _StarWatermarkPainter(color: AppColors.primary),
                  ),
                ),
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  children: [
                    // Avatar with white ring + terracotta camera button
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: AppColors.white,
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: 0.08),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              gradient: const LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [AppColors.casbah, AppColors.primary],
                              ),
                              image: profileImage != null
                                  ? DecorationImage(
                                      image: FileImage(profileImage!),
                                      fit: BoxFit.cover,
                                    )
                                  : null,
                            ),
                            alignment: Alignment.center,
                            child: profileImage == null
                                ? Text(
                                    initials,
                                    style: textTheme.headlineLarge?.copyWith(
                                      fontSize: 26,
                                      color: AppColors.white,
                                      letterSpacing: 1.2,
                                    ),
                                  )
                                : null,
                          ),
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: onPickImage,
                            child: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: AppColors.terracotta,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.16),
                                    blurRadius: 6,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.photo_camera,
                                color: AppColors.white,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Full name
                    Text(
                      fullName,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        color: AppColors.onSurface,
                      ),
                    ),
                    const SizedBox(height: 6),

                    // Status pill
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceHigh,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 6,
                            height: 6,
                            decoration: const BoxDecoration(
                              color: AppColors.ochre,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 6),
                          Text(
                            statusLabel,
                            style: textTheme.labelSmall?.copyWith(
                              color: AppColors.muted,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StarWatermarkPainter extends CustomPainter {
  final Color color;

  const _StarWatermarkPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(w * 0.50, 0)
      ..lineTo(w * 0.61, h * 0.35)
      ..lineTo(w * 0.98, h * 0.35)
      ..lineTo(w * 0.68, h * 0.57)
      ..lineTo(w * 0.79, h * 0.91)
      ..lineTo(w * 0.50, h * 0.70)
      ..lineTo(w * 0.21, h * 0.91)
      ..lineTo(w * 0.32, h * 0.57)
      ..lineTo(w * 0.02, h * 0.35)
      ..lineTo(w * 0.39, h * 0.35)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _StarWatermarkPainter oldDelegate) =>
      oldDelegate.color != color;
}
