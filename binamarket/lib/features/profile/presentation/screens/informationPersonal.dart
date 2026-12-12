import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/services/auth_service.dart';
import 'package:binamarket/features/auth/data/repositories/auth_repository.dart';
import 'package:binamarket/features/auth/logic/auth_cubit.dart';
import 'package:binamarket/features/auth/logic/auth_state.dart';
import 'package:binamarket/features/profile/logic/informationPersonalLogic.dart';
import 'package:binamarket/features/profile/logic/profile_cubit.dart';
import 'package:binamarket/features/profile/logic/profile_state.dart';
import 'package:binamarket/features/profile/presentation/widgets/PrivacyNoticeCard.dart';
import 'package:binamarket/features/profile/presentation/widgets/personalInfoField.dart';
import 'package:binamarket/features/profile/presentation/widgets/personalInfoHeader.dart';
import 'package:binamarket/l10n/app_localizations.dart';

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
  late String _initialPhone;
  late final String _initialEmail;
  bool _smsSheetOpen = false;
  bool _awaitingUpdateFlow = false;

  @override
  void initState() {
    super.initState();
    final profileState = context.read<ProfileCubit>().state;
    final user = profileState.user;
    _initialPhone = (user != null ? (user.phone ?? '') : widget.initialPhone).trim();
    _initialEmail = (user != null ? (user.email ?? '') : widget.initialEmail).trim();
    String? wilayaLabel = widget.initialWilayaLabel;
    if (wilayaLabel == null && user?.wilayaCode != null) {
      for (final w in algeriaWilayas) {
        if (int.tryParse(w.code) == user!.wilayaCode) {
          wilayaLabel = w.displayLabel;
          break;
        }
      }
    }
    File? imageFile = widget.initialProfileImage;
    if (imageFile == null &&
        user?.profileImagePath != null &&
        user!.profileImagePath!.isNotEmpty) {
      imageFile = File(user.profileImagePath!);
    }

    _logic = InformationPersonalLogic(
      initialFullName: user?.name ?? widget.initialFullName,
      initialPhone: user != null ? (user.phone ?? '') : widget.initialPhone,
      initialEmail: user != null ? (user.email ?? '') : widget.initialEmail,
      initialAddress: user != null ? (user.address ?? '') : widget.initialAddress,
      initialWilayaLabel: wilayaLabel,
      initialCommune:
          user != null ? profileState.communeName : widget.initialCommune,
      initialProfileImage: imageFile,
    );
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  bool get _hasPhoneChanged {
    final newPhone = _logic.phoneController.text.trim();
    if (newPhone.isEmpty) return false;
    final normNew = AuthRepository.normalizeDzPhone(newPhone);
    final normOld = AuthRepository.normalizeDzPhone(_initialPhone);
    if (normNew != null && normOld != null) {
      return normNew != normOld;
    }
    return newPhone != _initialPhone;
  }

  bool get _hasEmailChanged {
    final newEmail = _logic.emailController.text.trim();
    if (newEmail.isEmpty) return false;
    return newEmail.toLowerCase() != _initialEmail.toLowerCase();
  }

  void _saveProfileToDb({required String phone, required String email}) {
    context.read<ProfileCubit>().updateProfile(
          name: _logic.fullName,
          email: email,
          phone: phone,
          wilayaCode: int.tryParse(_logic.selectedWilaya.code),
          communeName: _logic.selectedCommune,
          address: _logic.addressController.text.trim(),
          profileImagePath: _logic.profileImage?.path,
        );
  }

  void _onSave() {
    if (!_logic.saveChanges()) return;
    final authCubit = context.read<AuthCubit>();
    final newPhone = _logic.phoneController.text.trim();
    final newEmail = _logic.emailController.text.trim();

    if (authCubit.isFirebaseUserSignedIn &&
        (_hasPhoneChanged || _hasEmailChanged)) {
      _awaitingUpdateFlow = true;
      if (_hasPhoneChanged) {
        authCubit.requestPhoneUpdate(newPhone);
      } else {
        authCubit.requestEmailUpdate(newEmail);
      }
      return;
    }

    _saveProfileToDb(phone: newPhone, email: newEmail);
  }

  void _showAuthErrorSnackBar(AuthFailureCode code) {
    final l10n = AppLocalizations.of(context);
    final message = switch (code) {
      AuthFailureCode.invalidEmail => l10n.authErrorInvalidEmail,
      AuthFailureCode.weakPassword => l10n.authErrorWeakPassword,
      AuthFailureCode.emailAlreadyInUse => l10n.authErrorEmailAlreadyInUse,
      AuthFailureCode.invalidCredential ||
      AuthFailureCode.wrongPassword ||
      AuthFailureCode.userNotFound => l10n.authErrorInvalidCredential,
      AuthFailureCode.invalidPhoneNumber => l10n.authErrorInvalidPhone,
      AuthFailureCode.invalidVerificationCode => l10n.authErrorInvalidSmsCode,
      AuthFailureCode.tooManyRequests => l10n.authErrorTooManyRequests,
      AuthFailureCode.networkError => l10n.authErrorNetwork,
      AuthFailureCode.cancelled => l10n.authErrorCancelled,
      AuthFailureCode.googleNotConfigured => l10n.authErrorGoogleNotConfigured,
      AuthFailureCode.requiresRecentLogin => l10n.authErrorRequiresRecentLogin,
      AuthFailureCode.credentialAlreadyInUse =>
        l10n.authErrorCredentialAlreadyInUse,
      AuthFailureCode.unsupportedPlatform ||
      AuthFailureCode.unknown => l10n.errorGeneric,
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: AppColors.mineral,
          content: Text(message),
        ),
      );
  }

  Future<void> _openSmsCodeSheet(String phoneNumber) async {
    if (_smsSheetOpen) return;
    _smsSheetOpen = true;
    final codeController = TextEditingController();
    final l10n = AppLocalizations.of(context);

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 24,
            right: 24,
            top: 24,
            bottom: MediaQuery.of(sheetCtx).viewInsets.bottom + 24,
          ),
          child: BlocBuilder<AuthCubit, AuthState>(
            builder: (ctx, authState) {
              final loading = authState.status == AuthStatus.loading;
              return Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.authSmsTitle,
                    style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                          color: AppColors.mineral,
                          fontWeight: FontWeight.w700,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.authSmsSubtitle(phoneNumber),
                    style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(
                          color: AppColors.muted,
                        ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: codeController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: l10n.authSmsCodeHint,
                      counterText: '',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: loading
                          ? null
                          : () {
                              final code = codeController.text.trim();
                              if (code.length < 4) return;
                              ctx
                                  .read<AuthCubit>()
                                  .confirmPhoneUpdateSmsCode(code);
                            },
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      child: loading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: AppColors.white,
                              ),
                            )
                          : Text(l10n.authSmsVerifyBtn),
                    ),
                  ),
                  const SizedBox(height: 8),
                  TextButton(
                    onPressed: loading
                        ? null
                        : () => ctx
                            .read<AuthCubit>()
                            .resendPhoneUpdateSmsCode(),
                    child: Text(l10n.authSmsResendBtn),
                  ),
                ],
              );
            },
          ),
        );
      },
    );

    codeController.dispose();
    _smsSheetOpen = false;
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return BlocListener<AuthCubit, AuthState>(
      listenWhen: (prev, curr) =>
          _awaitingUpdateFlow &&
          (prev.status != curr.status || prev.errorCode != curr.errorCode),
      listener: (context, authState) {
        if (authState.status == AuthStatus.phoneUpdateSmsSent &&
            authState.phoneNumber != null) {
          _openSmsCodeSheet(authState.phoneNumber!);
        } else if (authState.status == AuthStatus.phoneUpdated) {
          if (_smsSheetOpen && Navigator.of(context).canPop()) {
            Navigator.of(context).pop();
          }
          final updatedPhone =
              authState.phoneNumber ?? _logic.phoneController.text.trim();
          _initialPhone = updatedPhone;
          _logic.phoneController.text = updatedPhone;
          if (_hasEmailChanged) {
            context
                .read<AuthCubit>()
                .requestEmailUpdate(_logic.emailController.text.trim());
          } else {
            _awaitingUpdateFlow = false;
            _saveProfileToDb(phone: updatedPhone, email: _initialEmail);
          }
        } else if (authState.status == AuthStatus.emailVerificationSent) {
          _awaitingUpdateFlow = false;
          final sentTo =
              authState.pendingEmail ?? _logic.emailController.text.trim();
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.mineral,
                content: Text(l10n.authEmailVerificationSent(sentTo)),
              ),
            );
          _saveProfileToDb(
            phone: _initialPhone,
            email: _initialEmail,
          );
        } else if (authState.status == AuthStatus.failure &&
            authState.errorCode != null) {
          if (authState.errorCode != AuthFailureCode.invalidVerificationCode) {
            _awaitingUpdateFlow = false;
            if (_smsSheetOpen && Navigator.of(context).canPop()) {
              Navigator.of(context).pop();
            }
          }
          _showAuthErrorSnackBar(authState.errorCode!);
          context.read<AuthCubit>().clearError();
        }
      },
      child: BlocConsumer<ProfileCubit, ProfileState>(
      listenWhen: (prev, curr) =>
          (curr.action == ProfileAction.updated &&
              prev.action != ProfileAction.updated) ||
          (curr.status == ProfileStatus.failure &&
              curr.errorCode != ProfileErrorCode.none &&
              curr.errorCode != prev.errorCode),
      listener: (context, state) {
        if (state.action == ProfileAction.updated) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.mineral,
                content: Text(l10n.personalInfoUpdated),
              ),
            );
          Navigator.maybePop(context);
        } else if (state.status == ProfileStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.mineral,
                content: Text(l10n.personalInfoUpdateFailed),
              ),
            );
        }
      },
      builder: (context, profileState) {
        return Scaffold(
      backgroundColor: AppColors.surface,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.maybePop(context),
        ),
        title: Text(
          l10n.personalInfoTitle,
          style: textTheme.headlineSmall?.copyWith(fontSize: 18),
        ),
        actions: [
          Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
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
                            label: l10n.personalInfoFullNameLabel,
                            controller: _logic.fullNameController,
                            trailingIcon: Icons.person,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return l10n.personalInfoFullNameError;
                              }
                              return null;
                            },
                          ),

                          const SizedBox(height: 16),

                          PersonalInfoField(
                            label: l10n.personalInfoPhoneLabel,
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
                                    l10n.deliveryVerified,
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
                            label: l10n.personalInfoEmailLabel,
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
                            label: l10n.personalInfoAddressLabel,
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
                                l10n.personalInfoSaveChanges,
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
                                l10n.commonCancel,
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
      },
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
          labelText: AppLocalizations.of(context).loginWilayaHint,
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
          labelText: AppLocalizations.of(context).loginCommuneHint,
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
