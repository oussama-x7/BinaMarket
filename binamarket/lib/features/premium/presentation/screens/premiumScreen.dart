// ignore_for_file: file_names

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/premium/data/models/professional_model.dart';
import 'package:binamarket/features/premium/logic/premiumScreenLogic.dart';
import 'package:binamarket/features/premium/logic/premium_cubit.dart';
import 'package:binamarket/features/premium/logic/premium_state.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class PremiumScreen extends StatefulWidget {
  const PremiumScreen({
    super.key,
    this.onProjectTap,
    this.onMarketTap,
    this.onProfileTap,
    this.onNotificationsTap,
    this.onRequestSubmitted,
  });

  final VoidCallback? onProjectTap;
  final VoidCallback? onMarketTap;
  final VoidCallback? onProfileTap;
  final VoidCallback? onNotificationsTap;
  final ValueChanged<PremiumRequest>? onRequestSubmitted;

  @override
  State<PremiumScreen> createState() => _PremiumScreenState();
}

class _PremiumScreenState extends State<PremiumScreen> {
  static final Map<int, String> _wilayaNameByCode = {
    for (final w in algeriaWilayas) int.parse(w.code): w.name,
  };

  final PremiumScreenLogic _logic = PremiumScreenLogic();
  int? _selectedProjectId;
  bool _projectInitialized = false;

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  PremiumProfessional _toUiProfessional(
    BuildContext context,
    ProfessionalModel m,
  ) {
    final l10n = AppLocalizations.of(context);
    final parts = m.name.trim().split(RegExp(r'\s+'));
    final initials = parts.length >= 2
        ? '${parts.first[0]}${parts.last[0]}'.toUpperCase()
        : (m.name.isNotEmpty ? m.name[0].toUpperCase() : 'PR');
    final bioParts = (m.bio ?? '').split('•');
    final role = bioParts.isNotEmpty && bioParts.first.trim().isNotEmpty
        ? bioParts.first.trim()
        : (m.specialty == 'architect'
            ? l10n.premiumBoardArchitectFallback
            : l10n.premiumCivilEngFallback);
    final expertise = bioParts.length > 1
        ? bioParts.sublist(1).join('•').trim()
        : (m.bio ?? '');
    final wCode = m.wilayaCode;
    final location = wCode != null
        ? l10n.deliveryWilayaLabel('$wCode - ${_wilayaNameByCode[wCode] ?? l10n.commonAlgeria}')
        : l10n.premiumAllAlgeria;
    return PremiumProfessional(
      name: m.name,
      initials: initials,
      rating: m.rating ?? 4.8,
      reviewCount: 20,
      role: role,
      location: location,
      expertise: expertise,
      availability: l10n.premiumAvailable,
      serviceName: m.specialty == 'architect'
          ? l10n.premiumServiceArchPlans
          : l10n.premiumServiceProConsult,
    );
  }

  @override
  Widget build(BuildContext context) {
    final projects = context.select((ProjectsCubit c) => c.state.projects);
    final activeProjectId =
        context.select((ProjectsCubit c) => c.state.selectedProjectId);
    if (!_projectInitialized) {
      _selectedProjectId = activeProjectId;
      _projectInitialized = true;
    } else if (_selectedProjectId != null &&
        !projects.any((p) => p.id == _selectedProjectId)) {
      _selectedProjectId = activeProjectId;
    }

    return BlocConsumer<PremiumCubit, PremiumState>(
      listenWhen: (prev, curr) =>
          (curr.lastSubmittedRequestId != null &&
              prev.lastSubmittedRequestId != curr.lastSubmittedRequestId) ||
          (curr.status == PremiumStatus.failure &&
              curr.errorCode != PremiumErrorCode.none &&
              curr.errorCode != prev.errorCode),
      listener: (context, state) {
        if (state.lastSubmittedRequestId != null) {
          context.read<PremiumCubit>().clearLastSubmittedRequestId();
          _showSentSnackBar();
        } else if (state.status == PremiumStatus.failure) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.mineral,
                content: Text(AppLocalizations.of(context).premiumSubmitFailed),
              ),
            );
        }
      },
      builder: (context, premiumState) {
        return AnimatedBuilder(
          animation: _logic,
          builder: (context, _) => Scaffold(
            backgroundColor: AppColors.surface,
            body: SafeArea(
              child: Column(
                children: [
                  _buildFrameSwitcher(),
                  Expanded(
                    child: AnimatedSwitcher(
                      duration: const Duration(milliseconds: 220),
                      child: _logic.frame == PremiumScreenFrame.catalogue
                          ? _buildCatalogue(
                              premiumState,
                              key: const ValueKey('catalogue'),
                            )
                          : _buildRequestForm(
                              premiumState,
                              projects,
                              key: const ValueKey('request'),
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildFrameSwitcher() {
    final l10n = AppLocalizations.of(context);
    final showingCatalogue = _logic.frame == PremiumScreenFrame.catalogue;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 10),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainer,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _frameButton(
                      label: l10n.premiumTabCatalog,
                      active: showingCatalogue,
                      onTap: _logic.showCatalogue,
                    ),
                  ),
                  Expanded(
                    child: _frameButton(
                      label: l10n.premiumTabRequest,
                      active: !showingCatalogue,
                      showDot: true,
                      onTap: _logic.showRequestForm,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          const Icon(Icons.verified, size: 16, color: AppColors.muted),
          const SizedBox(width: 4),
          Text(
            l10n.premiumDpaCertifiedCaps,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.muted, letterSpacing: 0.5),
          ),
        ],
      ),
    );
  }

  Widget _frameButton({
    required String label,
    required bool active,
    required VoidCallback onTap,
    bool showDot = false,
  }) {
    return Material(
      color: active ? AppColors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: active ? AppColors.onSurface : AppColors.muted,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (showDot) ...[
                const SizedBox(width: 5),
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: AppColors.terracotta,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCatalogue(PremiumState premiumState, {Key? key}) {
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildHeroCard(),
          const SizedBox(height: 16),
          _buildServicesSection(),
          const SizedBox(height: 18),
          _buildZigzagSeparator(),
          const SizedBox(height: 10),
          _buildProfessionalsSection(premiumState),
        ],
      ),
    );
  }

  Widget _buildHeroCard() {
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [_cardShadow()],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _pill(
            l10n.premiumBadge,
            background: AppColors.ochre,
            foreground: AppColors.mineral,
            icon: Icons.auto_awesome,
          ),
          const SizedBox(height: 12),
          Text(
            l10n.premiumHeroTitle,
            style: Theme.of(context).textTheme.headlineSmall
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.premiumHeroSubtitle,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.muted, height: 1.4),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
            decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _trustMetric('100%', l10n.premiumMetricArchitects, AppColors.casbah),
                _trustMetric('24h', l10n.premiumMetricResponse, AppColors.terracotta),
                _trustMetric(l10n.deliveryFreePrice, l10n.premiumMetricQuote, AppColors.ochre),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _trustMetric(String value, String label, Color color) {
    return Expanded(
      child: Column(
        children: [
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: color, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.muted),
          ),
        ],
      ),
    );
  }

  Widget _buildServicesSection() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.premiumKeyServices,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            _pill(
              l10n.premiumModulesCount(PremiumScreenLogic.services.length),
              background: AppColors.surfaceHigh,
              foreground: AppColors.muted,
            ),
          ],
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, constraints) {
            final itemWidth = (constraints.maxWidth - 10) / 2;
            return Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                for (
                  var index = 0;
                  index < PremiumScreenLogic.services.length;
                  index++
                )
                  SizedBox(
                    width: itemWidth,
                    height: 216,
                    child: _serviceCard(
                      PremiumScreenLogic.services[index],
                      index: index,
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }

  Widget _serviceCard(PremiumService service, {required int index}) {
    final (background, foreground) = switch (index) {
      0 => (AppColors.surfaceHigh, AppColors.primary),
      1 => (AppColors.ochreFixed, AppColors.terracottaDeep),
      2 => (AppColors.errorContainer, AppColors.terracottaDeep),
      _ => (AppColors.surfaceContainer, AppColors.casbah),
    };

    return Material(
      color: AppColors.white,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: () => _logic.requestService(service),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(service.icon, color: foreground, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                service.name,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Expanded(
                child: Text(
                  service.description,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ),
              const SizedBox(height: 5),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      service.actionLabel,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: foreground,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  Icon(Icons.arrow_forward, size: 16, color: foreground),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildZigzagSeparator() {
    return Row(
      children: List.generate(
        19,
        (index) => Expanded(
          child: Transform.translate(
            offset: Offset(0, index.isEven ? -3 : 3),
            child: Container(
              height: 1.5,
              margin: const EdgeInsets.symmetric(horizontal: 1),
              color: AppColors.ochre.withValues(alpha: 0.65),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfessionalsSection(PremiumState premiumState) {
    final l10n = AppLocalizations.of(context);
    final uiPros = premiumState.professionals.isNotEmpty
        ? premiumState.professionals
            .map((m) => _toUiProfessional(context, m))
            .toList()
        : PremiumScreenLogic.professionals;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.premiumRecommendedPros,
                    style: Theme.of(context).textTheme.titleMedium
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.premiumRecommendedWilayas,
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.verified_user_outlined,
              size: 24,
              color: AppColors.ochre,
            ),
          ],
        ),
        const SizedBox(height: 12),
        for (final professional in uiPros) ...[
          _professionalCard(professional),
          const SizedBox(height: 10),
        ],
      ],
    );
  }

  Widget _professionalCard(PremiumProfessional professional) {
    final avatarColor = switch (professional.initials) {
      'AK' => AppColors.primary,
      'YB' => AppColors.terracotta,
      _ => AppColors.ochre,
    };
    final roleColor = switch (professional.initials) {
      'AK' => AppColors.casbah,
      'YB' => AppColors.terracotta,
      _ => AppColors.terracottaDeep,
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [_cardShadow()],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: avatarColor,
                child: Text(
                  professional.initials,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    color: AppColors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            professional.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(fontWeight: FontWeight.w700),
                          ),
                        ),
                        _ratingPill(professional),
                      ],
                    ),
                    const SizedBox(height: 3),
                    Text(
                      professional.role,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: roleColor,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Row(
                      children: [
                        Icon(
                          professional.initials == 'SM'
                              ? Icons.public
                              : Icons.location_on_outlined,
                          size: 14,
                          color: AppColors.muted,
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            professional.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              children: [
                Icon(Icons.task_alt, size: 16, color: roleColor),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    professional.expertise,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  professional.availability,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton.icon(
                onPressed: () => _logic.requestProfessional(professional),
                icon: const Icon(Icons.arrow_forward, size: 16),
                label: Text(AppLocalizations.of(context).premiumRequestBtn),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.white,
                  minimumSize: const Size(0, 44),
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  textStyle: Theme.of(context).textTheme.labelMedium
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _ratingPill(PremiumProfessional professional) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainer,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.star, size: 13, color: AppColors.ochre),
          const SizedBox(width: 2),
          Text(
            '${professional.rating.toStringAsFixed(1)} (${professional.reviewCount})',
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildRequestForm(
    PremiumState premiumState,
    List<dynamic> projects, {
    Key? key,
  }) {
    final l10n = AppLocalizations.of(context);
    final isLoading = premiumState.status == PremiumStatus.loading;
    return SingleChildScrollView(
      key: key,
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [_cardShadow()],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.outline.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(6),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.premiumCustomService,
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                          color: AppColors.terracottaDeep,
                          letterSpacing: 0.8,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.premiumRequestExpert,
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                    ],
                  ),
                ),
                IconButton.filledTonal(
                  tooltip: l10n.premiumCloseTooltip,
                  onPressed: _logic.showCatalogue,
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _fieldLabel(l10n.premiumSelectedService),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                children: [
                  const Icon(Icons.architecture, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _logic.selectedService.name,
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                  ),
                  _pill(
                    l10n.premiumDpaCertified,
                    background: AppColors.surfaceHigh,
                    foreground: AppColors.casbah,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            _fieldLabel(l10n.premiumTargetProject),
            const SizedBox(height: 6),
            DropdownButtonFormField<int?>(
              initialValue: _selectedProjectId,
              isExpanded: true,
              decoration: _inputDecoration(),
              items: [
                for (final project in projects)
                  DropdownMenuItem<int?>(
                    value: project.id as int?,
                    child: Text(project.name as String),
                  ),
                DropdownMenuItem<int?>(
                  value: null,
                  child: Text(l10n.premiumOtherSite),
                ),
              ],
              onChanged: (value) {
                setState(() => _selectedProjectId = value);
              },
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: _fieldLabel(l10n.premiumNeedsDetails)),
                Text(
                  l10n.premiumEditableExample,
                  style: Theme.of(context).textTheme.labelSmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
            const SizedBox(height: 6),
            TextFormField(
              initialValue: _logic.requestBrief,
              onChanged: _logic.updateRequestBrief,
              minLines: 3,
              maxLines: 5,
              textCapitalization: TextCapitalization.sentences,
              decoration: _inputDecoration(
                hintText: l10n.premiumNeedsHint,
                fillColor: AppColors.surfaceLow,
              ),
            ),
            const SizedBox(height: 14),
            _fieldLabel(l10n.premiumCallbackMethod),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _contactOption(
                      mode: PremiumContactMode.phone,
                      label: '0550 12 34 56',
                      icon: Icons.call,
                    ),
                  ),
                  Expanded(
                    child: _contactOption(
                      mode: PremiumContactMode.whatsapp,
                      label: l10n.premiumWhatsapp,
                      icon: Icons.chat,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.info_outline,
                    size: 18,
                    color: AppColors.ochre,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      l10n.premiumPricingNote,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted, height: 1.35),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 50,
              child: FilledButton.icon(
                onPressed: isLoading ? null : () => _submitRequest(premiumState),
                icon: const Icon(Icons.send, size: 18),
                label: Text(l10n.premiumSendRequest),
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.terracotta,
                  foregroundColor: AppColors.white,
                  textStyle: Theme.of(context).textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _contactOption({
    required PremiumContactMode mode,
    required String label,
    required IconData icon,
  }) {
    final active = _logic.contactMode == mode;
    return Material(
      color: active ? AppColors.white : Colors.transparent,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        borderRadius: BorderRadius.circular(24),
        onTap: () => _logic.selectContactMode(mode),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: active ? AppColors.casbah : AppColors.muted,
              ),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                    color: active ? AppColors.casbah : AppColors.muted,
                    fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    String? hintText,
    Color fillColor = AppColors.white,
  }) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: fillColor,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: const BorderSide(color: AppColors.casbah, width: 1.2),
      ),
    );
  }

  Widget _fieldLabel(String text) {
    return Text(
      text,
      style: Theme.of(context).textTheme.labelMedium
          ?.copyWith(color: AppColors.muted, fontWeight: FontWeight.w600),
    );
  }

  void _submitRequest(PremiumState premiumState) {
    final request = _logic.submitRequest();
    widget.onRequestSubmitted?.call(request);

    int? profId;
    for (final p in premiumState.professionals) {
      if (p.name == _logic.selectedProfessional.name) {
        profId = p.id;
        break;
      }
    }

    context.read<PremiumCubit>().submitRequest(
          professionalId: profId,
          projectId: _selectedProjectId,
          serviceName: _logic.selectedService.name,
          message: _logic.requestBrief,
        );
  }

  void _showSentSnackBar() {
    final l10n = AppLocalizations.of(context);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 5),
          backgroundColor: AppColors.mineral,
          content: Row(
            children: [
              const Icon(Icons.check_circle, color: AppColors.ochreFixed, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.premiumRequestSentTitle,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      l10n.premiumRequestSentDesc,
                    ),
                  ],
                ),
              ),
            ],
          ),
          action: SnackBarAction(
            label: l10n.premiumCloseAction,
            textColor: AppColors.ochreFixed,
            onPressed: () {},
          ),
        ),
      );
  }

  Widget _pill(
    String text, {
    required Color background,
    Color foreground = AppColors.onSurface,
    IconData? icon,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 14, color: foreground),
            const SizedBox(width: 4),
          ],
          Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelSmall
                ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }

  BoxShadow _cardShadow() => BoxShadow(
    color: AppColors.mineral.withValues(alpha: 0.045),
    blurRadius: 9,
    offset: const Offset(0, 2),
  );
}
