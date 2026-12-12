import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/localization/locale_cubit.dart';
import 'package:binamarket/features/profile/logic/profile_cubit.dart';
import 'package:binamarket/features/profile/logic/profile_state.dart';
import 'package:binamarket/features/profile/presentation/screens/informationPersonal.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/profile/logic/ProfileScreenLogic.dart';
import 'package:binamarket/features/profile/presentation/widgets/languageBottomSheet.dart';
import 'package:binamarket/features/profile/presentation/widgets/profileHeader.dart';
import 'package:binamarket/features/profile/presentation/widgets/settingsRow.dart';
import 'package:binamarket/features/profile/presentation/widgets/settingsSection.dart';
import 'package:binamarket/features/profile/presentation/widgets/wilayaPickerSheet.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class ProfileScreen extends StatefulWidget {
  final String initialFullName;
  final String initialPhone;
  final String initialEmail;
  final String initialWilaya;
  final String initialCommune;
  final int activeProjectsCount;
  final String activeProjectSummary;
  final VoidCallback? onMyProjects;
  final VoidCallback? onNewProject;
  final VoidCallback? onOrdersAndQuotes;
  final VoidCallback? onLogout;
  final void Function({
    required String fullName,
    required String phone,
    required String email,
    required String address,
    required String wilayaLabel,
    required String commune,
    dynamic profileImage,
  })?
  onProfileUpdated;

  const ProfileScreen({
    super.key,
    this.initialFullName = 'Oussama Bouziane',
    this.initialPhone = '0553680175',
    this.initialEmail = 'oussama.bouziane@ensia.edu.dz',
    this.initialWilaya = '43 - Mila (northeastern Algeria)',
    this.initialCommune = 'Mila',
    this.activeProjectsCount = 1,
    this.activeProjectSummary = 'Villa - Mila (Structural work)',
    this.onMyProjects,
    this.onNewProject,
    this.onOrdersAndQuotes,
    this.onLogout,
    this.onProfileUpdated,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static final Map<int, String> _wilayaLabelByCode = {
    for (final w in algeriaWilayas) int.parse(w.code): w.displayLabel,
  };

  late final ProfileScreenLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = ProfileScreenLogic(
      initialFullName: widget.initialFullName,
      initialPhone: widget.initialPhone,
      initialEmail: widget.initialEmail,
      initialWilaya: widget.initialWilaya,
      initialCommune: widget.initialCommune,
    );
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  String _initialsFor(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts.first.isEmpty) return 'BM';
    if (parts.length == 1) return parts.first[0].toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  String _languageSubtitle(String code) {
    return switch (code) {
      'fr' => 'Français (Algérie)',
      'ar' => 'العربية (الجزائر)',
      _ => 'English',
    };
  }

  void _openLanguageSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const Languagebottomsheet(),
    );
  }

  Future<void> _openPersonalInfo() async {
    _logic.onEditProfile();
    await Navigator.push<void>(
      context,
      MaterialPageRoute(builder: (_) => const InformationPersonalScreen()),
    );
  }

  void _openWilayaPicker(ProfileState profileState) {
    final user = profileState.user;
    final currentLabel =
        _wilayaLabelByCode[user?.wilayaCode] ?? widget.initialWilaya;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WilayaPickerSheet(
        currentWilayaLabel: currentLabel,
        onWilayaSelected: (label) {
          final codeStr = label.split(' - ').first.trim();
          final parsedCode = int.tryParse(codeStr);
          if (user != null) {
            context.read<ProfileCubit>().updateProfile(
              name: user.name,
              email: user.email ?? '',
              phone: user.phone ?? '',
              wilayaCode: parsedCode,
              address: user.address,
              profileImagePath: user.profileImagePath,
            );
          }
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);
    final activeLangCode = context.watch<LocaleCubit>().state.languageCode;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: BlocBuilder<ProfileCubit, ProfileState>(
          buildWhen: (prev, curr) =>
              prev.user != curr.user ||
              prev.notificationsEnabled != curr.notificationsEnabled ||
              prev.communeName != curr.communeName,
          builder: (context, profileState) {
            final user = profileState.user;
            final fullName = user?.name ?? widget.initialFullName;
            final phone = user != null ? (user.phone ?? '') : widget.initialPhone;
            final wilayaLabel = user != null
                ? (_wilayaLabelByCode[user.wilayaCode] ?? '')
                : widget.initialWilaya;
            final profileImage =
                (user?.profileImagePath != null &&
                    user!.profileImagePath!.isNotEmpty)
                ? File(user.profileImagePath!)
                : null;

            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(
                    intials: _initialsFor(fullName),
                    fullName: fullName,
                    phone: phone,
                    location: wilayaLabel,
                    memberType: l10n.profileMemberType,
                    profileImage: profileImage,
                    onEditProfile: _openPersonalInfo,
                  ),
                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SettingsSection(
                          title: l10n.profileProjectsSection,
                          trailing: _buildBadge(
                            textTheme,
                            l10n.profileActiveCount(widget.activeProjectsCount),
                          ),
                          children: [
                            SettingsRow(
                              icon: Icons.foundation,
                              title: l10n.profileMyProjects,
                              subtitle: widget.activeProjectSummary,
                              trailing: _chevron,
                              onTap: widget.onMyProjects ?? _logic.onMyProjects,
                            ),

                            SettingsRow(
                              icon: Icons.add_circle,
                              iconColor: AppColors.primary,
                              iconBgcolor: const Color(0xFFD5E3FF),
                              title: l10n.profileNewProject,
                              titleColor: AppColors.primary,
                              onTap: widget.onNewProject ?? _logic.onNewProject,
                            ),

                            SettingsRow(
                              icon: Icons.receipt_long,
                              iconColor: AppColors.ochre,
                              title: l10n.profileQuotesOrders,
                              subtitle: l10n.profileScheduledDeliveries,
                              subtitleColor: AppColors.ochre,
                              subtitleWeight: FontWeight.w500,
                              trailing: _chevron,
                              showDivider: false,
                              onTap:
                                  widget.onOrdersAndQuotes ??
                                  _logic.onOrdersAndQuotes,
                            ),
                          ],
                        ),

                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 20),
                          child: Center(
                            child: Opacity(
                              opacity: 0.25,
                              child: CustomPaint(
                                size: const Size(120, 8),
                                painter: _ChevronLinePainter(
                                  color: const Color(0xFF825422),
                                ),
                              ),
                            ),
                          ),
                        ),

                        SettingsSection(
                          title: l10n.profileAppPreferences,
                          children: [
                            SettingsRow(
                              icon: Icons.translate,
                              title: l10n.profileLanguage,
                              subtitle: _languageSubtitle(activeLangCode),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x0fffdbcd),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      activeLangCode.toUpperCase(),
                                      style: textTheme.labelSmall?.copyWith(
                                        color: const Color(0xFF360F00),
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 4),
                                  const Icon(
                                    Icons.expand_more,
                                    color: AppColors.muted,
                                    size: 20,
                                  ),
                                ],
                              ),
                              onTap: _openLanguageSheet,
                            ),

                            SettingsRow(
                              icon: Icons.map,
                              title: l10n.profileDefaultWilaya,
                              subtitle: wilayaLabel,
                              trailing: _chevron,
                              onTap: () => _openWilayaPicker(profileState),
                            ),

                            SettingsRow(
                              icon: Icons.notifications_active,
                              title: l10n.profileNotificationsTitle,
                              subtitle: l10n.profileNotificationsSub,
                              showDivider: false,
                              trailing: Switch(
                                value: profileState.notificationsEnabled,
                                onChanged: (v) => context
                                    .read<ProfileCubit>()
                                    .toggleNotifications(v),
                                activeThumbColor: AppColors.white,
                                activeTrackColor: AppColors.casbah,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        SettingsSection(
                          title: l10n.profileSupportSection,
                          children: [
                            SettingsRow(
                              icon: Icons.support_agent,
                              title: l10n.profileHelpSupport,
                              subtitle: l10n.profileHelpSupportSub,
                              trailing: _chevron,
                              onTap: _logic.onSupport,
                            ),

                            SettingsRow(
                              icon: Icons.info,
                              title: l10n.profileAbout,
                              subtitle: l10n.profileAboutSub,
                              trailing: _chevron,
                              showDivider: false,
                              onTap: _logic.onAbout,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        SizedBox(
                          height: 48,
                          child: ElevatedButton.icon(
                            onPressed: widget.onLogout ?? _logic.onLogout,
                            icon: const Icon(Icons.logout, size: 20),
                            label: Text(
                              l10n.profileSignOut,
                              style: textTheme.labelLarge?.copyWith(
                                color: const Color(0xFF93000A),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.errorContainer,
                              foregroundColor: const Color(0xFF93000A),
                              elevation: 0,
                              shape: const StadiumBorder(),
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Column(
                          children: [
                            Opacity(
                              opacity: 0.35,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  CustomPaint(
                                    size: const Size(40, 6),
                                    painter: _ChevronLinePainter(
                                      color: AppColors.outline,
                                    ),
                                  ),

                                  Container(
                                    width: 6,
                                    height: 6,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    decoration: const BoxDecoration(
                                      color: AppColors.terracotta,
                                      shape: BoxShape.circle,
                                    ),
                                  ),
                                  CustomPaint(
                                    size: const Size(40, 6),
                                    painter: _ChevronLinePainter(
                                      color: AppColors.outline,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 8),

                            Text(
                              l10n.profileFooter,
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.muted,
                                letterSpacing: 0.4,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget get _chevron =>
      const Icon(Icons.chevron_right, color: AppColors.muted, size: 20);

  Widget _buildBadge(TextTheme textTheme, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(999),
      ),

      child: Text(
        text,
        style: textTheme.labelSmall?.copyWith(
          color: AppColors.muted,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _ChevronLinePainter extends CustomPainter {
  final Color color;
  const _ChevronLinePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.4
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()..moveTo(0, size.height);
    const step = 10.0;
    bool up = true;
    for (double x = step / 2; x <= size.width; x += step / 2) {
      path.lineTo(x, up ? 0 : size.height);
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ChevronLinePainter oldDelegate) =>
      oldDelegate.color != color;
}
