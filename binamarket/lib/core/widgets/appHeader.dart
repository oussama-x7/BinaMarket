import 'dart:io';

import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/projects/data/models/projects_model.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class StitchAppHeader extends StatelessWidget implements PreferredSizeWidget {
  final List<ProjectModel> projects;
  final ProjectModel? activeProject;
  final ValueChanged<int> onSelectProject;
  final VoidCallback onCreateProject;
  final VoidCallback onNotificationsTap;
  final VoidCallback onProfileTap;
  final int unreadCount;
  final File? profileImage;

  const StitchAppHeader({
    super.key,
    required this.projects,
    required this.activeProject,
    required this.onSelectProject,
    required this.onCreateProject,
    required this.onNotificationsTap,
    required this.onProfileTap,
    this.unreadCount = 0,
    this.profileImage,
  });

  @override
  Size get preferredSize => const Size.fromHeight(64);

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface.withValues(alpha: 0.92),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          height: 64,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                // Project switcher + Wilaya badge
                Expanded(
                  child: Row(
                    children: [
                      Flexible(
                        child: PopupMenuButton<int>(
                          onSelected: (value) {
                            if (value == -1) {
                              onCreateProject();
                            } else {
                              onSelectProject(value);
                            }
                          },
                          itemBuilder: (context) => [
                            ...projects.where((p) => p.id != null).map(
                              (p) => PopupMenuItem<int>(
                                value: p.id!,
                                child: Row(
                                  children: [
                                    Icon(
                                      p.id == activeProject?.id
                                          ? Icons.check_circle
                                          : Icons.account_balance,
                                      size: 18,
                                      color: AppColors.casbah,
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        p.name,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            const PopupMenuDivider(),
                            PopupMenuItem<int>(
                              value: -1,
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.add_circle_outline,
                                    size: 18,
                                    color: AppColors.terracotta,
                                  ),
                                  const SizedBox(width: 8),
                                  Text(l10n.headerNewProject),
                                ],
                              ),
                            ),
                          ],
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLow,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.account_balance,
                                  size: 18,
                                  color: AppColors.casbah,
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    activeProject?.name ?? l10n.headerNoProjectsYet,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.titleSmall?.copyWith(
                                      color: AppColors.onSurface,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 2),
                                const Icon(
                                  Icons.expand_more,
                                  size: 16,
                                  color: AppColors.muted,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (activeProject != null) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.ochreFixed,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            activeProject!.wilayaBadge,
                            style: textTheme.labelSmall?.copyWith(
                              color: const Color(0xFF2C1600),
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Notification bell
                Stack(
                  children: [
                    IconButton(
                      onPressed: onNotificationsTap,
                      icon: const Icon(
                        Icons.notifications_outlined,
                        color: AppColors.muted,
                        size: 22,
                      ),
                      tooltip: l10n.headerNotificationsTooltip,
                    ),
                    if (unreadCount > 0)
                      PositionedDirectional(
                        top: 10,
                        end: 10,
                        child: Container(
                          width: 9,
                          height: 9,
                          decoration: BoxDecoration(
                            color: AppColors.terracottaDeep,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: AppColors.surface,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(width: 4),

                // Profile avatar button
                GestureDetector(
                  onTap: onProfileTap,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      shape: BoxShape.circle,
                      image: profileImage != null
                          ? DecorationImage(
                              image: FileImage(profileImage!),
                              fit: BoxFit.cover,
                            )
                          : null,
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.1),
                          blurRadius: 4,
                        ),
                      ],
                    ),
                    child: profileImage == null
                        ? const Icon(
                            Icons.person,
                            color: AppColors.white,
                            size: 18,
                          )
                        : null,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
