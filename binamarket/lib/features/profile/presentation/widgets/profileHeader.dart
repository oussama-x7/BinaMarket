import 'dart:io';

import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class ProfileHeader extends StatelessWidget {
  final String intials;
  final String fullName;
  final String phone;
  final String location;
  final String memberType;
  final File? profileImage;
  final VoidCallback onEditProfile;

  const ProfileHeader({
    super.key,
    required this.intials,
    required this.fullName,
    required this.phone,
    required this.location,
    required this.memberType,
    this.profileImage,
    required this.onEditProfile,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),

      child: ClipRRect(
        borderRadius: const BorderRadius.vertical(bottom: Radius.circular(40)),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned(
              top: -48,
              right: -48,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.06,
                  child: CustomPaint(
                    size: const Size(220, 220),
                    painter: _ZelligeStarPainter(color: AppColors.primary),
                  ),
                ),
              ),
            ),

            SizedBox(
              width: double.infinity,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        CircleAvatar(
                          radius: 40,
                          backgroundColor: AppColors.casbah,
                          backgroundImage: profileImage != null
                              ? FileImage(profileImage!)
                              : null,
                          child: profileImage == null
                              ? Text(
                                  intials,
                                  style: textTheme.headlineLarge?.copyWith(
                                    fontSize: 26,
                                    color: AppColors.white,
                                    letterSpacing: 1.2,
                                  ),
                                )
                              : null,
                        ),
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: GestureDetector(
                            onTap: onEditProfile,
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: AppColors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.12),
                                    blurRadius: 4,
                                    offset: const Offset(0, 1),
                                  ),
                                ],
                              ),
                              child: const Icon(
                                Icons.edit,
                                color: AppColors.primary,
                                size: 16,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),

                    Text(
                      fullName,
                      style: textTheme.headlineMedium?.copyWith(
                        fontSize: 20,
                        color: AppColors.onSurface,
                      ),
                    ),

                    const SizedBox(height: 2),

                    Text(
                      phone,
                      style: textTheme.bodyMedium?.copyWith(
                        color: AppColors.muted,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: AppColors.ochre,
                          size: 16,
                        ),

                        const SizedBox(width: 4),

                        Text(
                          location,
                          style: textTheme.labelMedium?.copyWith(
                            color: AppColors.muted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 10),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.ochreFixed,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.verified_user,
                            size: 15,
                            color: Color(0xFF784C1A),
                          ),
                          const SizedBox(width: 5),
                          Text(
                            memberType,
                            style: textTheme.labelMedium?.copyWith(
                              color: const Color(0xFF784C1A),
                              fontWeight: FontWeight.w600,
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

class _ZelligeStarPainter extends CustomPainter {
  final Color color;

  const _ZelligeStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final fillPaint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    // 4-pointed star
    final starPath = Path()
      ..moveTo(w * 0.50, 0)
      ..lineTo(w * 0.64, h * 0.36)
      ..lineTo(w, h * 0.50)
      ..lineTo(w * 0.64, h * 0.64)
      ..lineTo(w * 0.50, h)
      ..lineTo(w * 0.36, h * 0.64)
      ..lineTo(0, h * 0.50)
      ..lineTo(w * 0.36, h * 0.36)
      ..close();
    canvas.drawPath(starPath, fillPaint);

    // Rotated square to form the 8-pointed Zellige star
    canvas.save();
    canvas.translate(w * 0.5, h * 0.5);
    canvas.rotate(0.785398); // 45 degrees in radians
    canvas.drawRect(
      Rect.fromCenter(center: Offset.zero, width: w * 0.5, height: h * 0.5),
      fillPaint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ZelligeStarPainter oldDelegate) =>
      oldDelegate.color != color;
}
