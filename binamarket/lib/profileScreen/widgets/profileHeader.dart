import 'package:flutter/material.dart';

import '../../theme/colors.dart';

class ProfileHeader extends StatelessWidget {
  final String intials;
  final String fullName;
  final String phone;
  final String location;
  final String memberType;
  final VoidCallback onEditProfile;

  const ProfileHeader({
    super.key,
    required this.intials,
    required this.fullName,
    required this.phone,
    required this.location,
    required this.memberType,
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
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                CircleAvatar(
                  radius: 40,
                  backgroundColor: AppColors.casbah,
                  child: Text(
                    intials,
                    style: textTheme.headlineLarge?.copyWith(
                      fontSize: 26,
                      color: AppColors.white,
                      letterSpacing: 1.2,
                    ),
                  ),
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
              style: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
            ),

            const SizedBox(height: 6),

            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_on, color: AppColors.ochre, size: 16),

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
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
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
    );
  }
}
