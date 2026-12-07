import 'dart:io';

import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/features/profile/logic/informationPersonalLogic.dart';
import 'package:binamarket/features/profile/presentation/widgets/PrivacyNoticeCard.dart';
import 'package:binamarket/features/profile/presentation/widgets/personalInfoField.dart';
import 'package:binamarket/features/profile/presentation/widgets/personalInfoHeader.dart';

class InformationPersonalScreen extends StatefulWidget {
  final String initialFullName;
  final String initialPhone;
  final String initialEmail;
  final String initialAddress;
  final String? initialWilayaLabel;
  final String? initialCommune;
  final File? initialProfileImage;

  const InformationPersonalScreen({
    super.key,
    this.initialFullName = 'Oussama Bouziane',
    this.initialPhone = '0553680175',
    this.initialEmail = 'oussama.bouziane@ensia.edu.dz',
    this.initialAddress = 'lot 300 DNC , Mila',
    this.initialWilayaLabel,
    this.initialCommune = 'Mila',
    this.initialProfileImage,
  });

  @override
  State<InformationPersonalScreen> createState() =>
      _InformationPersonalScreenState();
}

class _InformationPersonalScreenState extends State<InformationPersonalScreen> {
  late final InformationPersonalLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = InformationPersonalLogic(
      initialFullName: widget.initialFullName,
      initialPhone: widget.initialPhone,
      initialEmail: widget.initialEmail,
      initialAddress: widget.initialAddress,
      initialWilayaLabel: widget.initialWilayaLabel,
      initialCommune: widget.initialCommune,
      initialProfileImage: widget.initialProfileImage,
    );
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_logic.saveChanges()) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mineral,
          content: Text('Personal information updated successfully.'),
        ),
      );
    Navigator.maybePop(context, {
      'fullName': _logic.fullName,
      'phone': _logic.phoneController.text.trim(),
      'email': _logic.emailController.text.trim(),
      'address': _logic.addressController.text.trim(),
      'wilaya': _logic.selectedWilaya.displayLabel,
      'commune': _logic.selectedCommune ?? '',
      'profileImage': _logic.profileImage,
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          'Personal Information',
          style: textTheme.headlineSmall?.copyWith(fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Image.asset(
              'assets/data/images/logo.png',
              height: 28,
              fit: BoxFit.contain,
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: ListenableBuilder(
          listenable: _logic,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  PersonalInfoHeader(
                    initials: _logic.initials,
                    fullName: _logic.fullName,
                    statusLabel: _logic.statusLabel,
                    profileImage: _logic.profileImage,
                    onPickImage: _logic.pickProfileImage,
                  ),

                  const SizedBox(height: 8),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Form(
                      key: _logic.formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          PersonalInfoField(
                            label: "Full Name",
                            controller: _logic.fullNameController,
                            trailingIcon: Icons.person,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Please Enter your full name ';
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          PersonalInfoField(
                            label: "Phone Number (+213)",
                            controller: _logic.phoneController,
                            keyboardType: TextInputType.phone,
                            trailingWidget: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.ochreSoft,
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  const Icon(
                                    Icons.verified,
                                    size: 14,
                                    color: Color(0xFF784C1A),
                                  ),
                                  const SizedBox(width: 4),

                                  Text(
                                    'Verified',
                                    style: textTheme.labelSmall?.copyWith(
                                      color: const Color(0xFF784C1A),
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),

                          const SizedBox(height: 16),

                          PersonalInfoField(
                            label: 'Email Address',
                            controller: _logic.emailController,
                            keyboardType: TextInputType.emailAddress,
                            trailingIcon: Icons.email,
                          ),

                          const SizedBox(height: 16),

                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(child: _buildWilayaDropdown(textTheme)),
                              const SizedBox(width: 12),
                              Expanded(child: _buildCommuneDropdown(textTheme)),
                            ],
                          ),

                          const SizedBox(height: 16),

                          PersonalInfoField(
                            label: 'Default Site / Address',
                            controller: _logic.addressController,
                            trailingIcon: Icons.foundation,
                          ),

                          Padding(
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            child: Center(
                              child: Opacity(
                                opacity: 0.4,
                                child: CustomPaint(
                                  size: const Size(140, 10),
                                  painter: _ZigzagPainter(
                                    color: const Color(0xFF825422),
                                  ),
                                ),
                              ),
                            ),
                          ),

                          const PrivacyNoticeCard(),
                          const SizedBox(height: 20),

                          SizedBox(
                            height: 48,
                            child: FilledButton.icon(
                              onPressed: _onSave,
                              icon: const Icon(Icons.save, size: 18),
                              label: Text(
                                'Save Changes',
                                style: textTheme.labelLarge?.copyWith(
                                  color: AppColors.white,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              style: FilledButton.styleFrom(
                                backgroundColor: AppColors.terracotta,
                                foregroundColor: AppColors.white,
                                shape: const StadiumBorder(),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),

                          SizedBox(
                            height: 44,
                            child: TextButton(
                              onPressed: () => Navigator.maybePop(context),
                              style: TextButton.styleFrom(
                                foregroundColor: AppColors.primary,
                                shape: const StadiumBorder(),
                              ),
                              child: Text(
                                'Cancel',
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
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

  Widget _buildWilayaDropdown(TextTheme textTheme) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: DropdownButtonFormField<Wilaya>(
        initialValue: _logic.selectedWilaya,
        isExpanded: true,
        icon: const Icon(Icons.expand_more, color: AppColors.outline, size: 18),
        decoration: InputDecoration(
          labelText: 'Wilaya',
          labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          floatingLabelStyle: textTheme.labelMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items: algeriaWilayas.map((wilaya) {
          return DropdownMenuItem<Wilaya>(
            value: wilaya,
            child: Text(
              '${wilaya.code} - ${wilaya.name}',
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.onSurface),
            ),
          );
        }).toList(),
        onChanged: (wilaya) {
          if (wilaya != null) _logic.setWilaya(wilaya);
        },
      ),
    );
  }

  Widget _buildCommuneDropdown(TextTheme textTheme) {
    final communes = _logic.communesForSelectedWilaya;
    final selectedValue =
        communes.contains(_logic.selectedCommune) ? _logic.selectedCommune : null;

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: DropdownButtonFormField<String>(
        key: ValueKey('${_logic.selectedWilaya.code}-${communes.length}'),
        initialValue: selectedValue,
        isExpanded: true,
        icon: const Icon(Icons.expand_more, color: AppColors.outline, size: 18),
        decoration: InputDecoration(
          labelText: 'Commune',
          labelStyle: textTheme.bodyMedium?.copyWith(color: AppColors.muted),
          floatingLabelStyle: textTheme.labelMedium?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w600,
          ),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
        ),
        items: communes.map((commune) {
          return DropdownMenuItem<String>(
            value: commune,
            child: Text(
              commune,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodyMedium?.copyWith(color: AppColors.onSurface),
            ),
          );
        }).toList(),
        onChanged: (commune) {
          if (commune != null) _logic.setCommune(commune);
        },
      ),
    );
  }
}

class _ZigzagPainter extends CustomPainter {
  final Color color;

  const _ZigzagPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()..moveTo(0, size.height * 0.6);
    const step = 12.0;
    bool up = true;
    for (double x = step / 2; x <= size.width; x += step / 2) {
      path.lineTo(x, up ? 0 : size.height * 0.6);
      up = !up;
    }
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ZigzagPainter oldDelegate) =>
      oldDelegate.color != color;
}
