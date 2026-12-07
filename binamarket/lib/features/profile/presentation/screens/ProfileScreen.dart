import 'package:flutter/material.dart';

import 'package:binamarket/features/profile/presentation/screens/informationPersonal.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/profile/logic/ProfileScreenLogic.dart';
import 'package:binamarket/features/profile/presentation/widgets/languageBottomSheet.dart';
import 'package:binamarket/features/profile/presentation/widgets/profileHeader.dart';
import 'package:binamarket/features/profile/presentation/widgets/settingsRow.dart';
import 'package:binamarket/features/profile/presentation/widgets/settingsSection.dart';
import 'package:binamarket/features/profile/presentation/widgets/wilayaPickerSheet.dart';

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
  })? onProfileUpdated;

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

  void _openLanguageSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Languagebottomsheet(
        currentLanguage: _logic.selectedLanguage,
        onLanguageChanged: _logic.setLanguage,
      ),
    );
  }

  Future<void> _openPersonalInfo() async {
    _logic.onEditProfile();
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(
        builder: (_) => InformationPersonalScreen(
          initialFullName: _logic.fullName,
          initialPhone: _logic.phone,
          initialEmail: _logic.email,
          initialAddress: _logic.address,
          initialWilayaLabel: _logic.selectedWilaya,
          initialCommune: _logic.commune,
          initialProfileImage: _logic.profileImage,
        ),
      ),
    );
    if (result != null) {
      _logic.updateProfile(
        fullName: result['fullName'] as String,
        phone: result['phone'] as String,
        email: result['email'] as String,
        address: result['address'] as String,
        wilayaLabel: result['wilaya'] as String,
        commune: result['commune'] as String,
        profileImage: result['profileImage'],
      );
      widget.onProfileUpdated?.call(
        fullName: result['fullName'] as String,
        phone: result['phone'] as String,
        email: result['email'] as String,
        address: result['address'] as String,
        wilayaLabel: result['wilaya'] as String,
        commune: result['commune'] as String,
        profileImage: result['profileImage'],
      );
    }
  }

  void _openWilayaPicker() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WilayaPickerSheet(
        currentWilayaLabel: _logic.selectedWilaya,
        onWilayaSelected: _logic.setWilaya,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _logic,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ProfileHeader(
                    intials: _logic.initials,
                    fullName: _logic.fullName,
                    phone: _logic.phone,
                    location: _logic.selectedWilaya,
                    memberType: 'Individual Member',
                    profileImage: _logic.profileImage,
                    onEditProfile: _openPersonalInfo,
                  ),
                  const SizedBox(height: 24),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SettingsSection(
                          title: 'Projects & Construction',
                          trailing: _buildBadge(
                            textTheme,
                            '${widget.activeProjectsCount} active',
                          ),
                          children: [
                            SettingsRow(
                              icon: Icons.foundation,
                              title: 'My Projects',
                              subtitle: widget.activeProjectSummary,
                              trailing: _chevron,
                              onTap: widget.onMyProjects ?? _logic.onMyProjects,
                            ),

                            SettingsRow(
                              icon: Icons.add_circle,
                              iconColor: AppColors.primary,
                              iconBgcolor: const Color(0xFFD5E3FF),
                              title: '+ New Construction Project',
                              titleColor: AppColors.primary,
                              onTap: widget.onNewProject ?? _logic.onNewProject,
                            ),

                            SettingsRow(
                              icon: Icons.receipt_long,
                              iconColor: AppColors.ochre,
                              title: 'Quotes & Market Orders',
                              subtitle: '2 scheduled deliveries',
                              subtitleColor: AppColors.ochre,
                              subtitleWeight: FontWeight.w500,
                              trailing: _chevron,
                              showDivider: false,
                              onTap: widget.onOrdersAndQuotes ??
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
                          title: 'App Preferences',
                          children: [
                            SettingsRow(
                              icon: Icons.translate,
                              title: 'Language',
                              subtitle: _logic.languageSubtitle,
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFDBCD),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                    child: Text(
                                      _logic.languageCodeBadge,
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
                              title: 'Default Wilaya',
                              subtitle: _logic.selectedWilaya,
                              trailing: _chevron,
                              onTap: _openWilayaPicker,
                            ),

                            SettingsRow(
                              icon: Icons.notifications_active,
                              title: 'Construction Notification',
                              subtitle: 'Delivery reminders & budget alerts',
                              showDivider: false,
                              trailing: Switch(
                                value: _logic.notificationsEnabled,
                                onChanged: _logic.toggleNotifications,
                                activeThumbColor: AppColors.white,
                                activeTrackColor: AppColors.casbah,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        SettingsSection(
                          title: 'Support & legal',
                          children: [
                            SettingsRow(
                              icon: Icons.support_agent,
                              title: 'Help & Technical Support',
                              subtitle: 'Construction FAQ , direct contact',
                              trailing: _chevron,
                              onTap: _logic.onSupport,
                            ),

                            SettingsRow(
                              icon: Icons.info,
                              title: 'About BinaaMarket',
                              subtitle: 'Version 1.00.0 • Made for Algeria ',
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
                              'Sign Out',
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
                              'BinaaMarket • Building Algeria with confidence',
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
