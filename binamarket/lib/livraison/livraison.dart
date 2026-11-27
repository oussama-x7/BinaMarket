import 'package:flutter/material.dart';

import '../shared/core/app_theme.dart';
import '../shared/widgets/app_bottom_nav.dart';
import '../shared/widgets/app_card.dart';
import '../shared/widgets/app_pill.dart';
import '../shared/widgets/app_top_bar.dart';
import '../shared/widgets/empty_state_card.dart';
import '../shared/widgets/order_confirmation_sheet.dart';
import '../shared/widgets/pressable_scale.dart';
import '../shared/widgets/quantity_stepper.dart';
import '../shared/widgets/radio_option_tile.dart';
import '../shared/widgets/zigzag_line.dart';
import 'livraisonLogic.dart';



class LivraisonScreen extends StatefulWidget {
  const LivraisonScreen({
    super.key,
    this.logic,
    this.showChrome = true,
    this.bottomNavIndex = 1,
    this.onBottomNavSelected,
    this.onBrowseMaterials,
    this.onViewTracking,
  });

  final LivraisonLogic? logic;

  final bool showChrome;
  final int bottomNavIndex;
  final ValueChanged<int>? onBottomNavSelected;

  final VoidCallback? onBrowseMaterials;

  final VoidCallback? onViewTracking;

  @override
  State<LivraisonScreen> createState() => _LivraisonScreenState();
}

class _LivraisonScreenState extends State<LivraisonScreen> {
  static const double _maxContentWidth = 640;

  late final LivraisonLogic _logic = widget.logic ?? LivraisonLogic();

  @override
  void dispose() {
    if (widget.logic == null) _logic.dispose();
    super.dispose();
  }

  Future<void> _confirmOrder() async {
    final ok = await _logic.submitOrder();
    if (!ok || !mounted) return;
    await showOrderConfirmationSheet(
      context,
      OrderConfirmationData(
        reference: _logic.orderReference ?? '',
        supplierName: _logic.supplier.name.split('&').first.trim(),
        deliveryEstimate: _logic.deliveryEstimate,
        location: _logic.siteShortName,
        totalText: formatDA(_logic.total),
        onViewTracking: widget.onViewTracking,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final media = MediaQuery.of(context);
    final topPad = widget.showChrome
        ? AppTopBar.contentHeight + media.padding.top
        : media.padding.top;
    final bottomPad =
        (widget.showChrome ? 96.0 : 24.0) + media.padding.bottom;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: Stack(
        children: [
          Positioned.fill(
            child: ListenableBuilder(
              listenable: _logic,
              builder: (context, _) => SingleChildScrollView(
                padding: EdgeInsets.only(top: topPad, bottom: bottomPad),
                child: Center(
                  child: ConstrainedBox(
                    constraints:
                        const BoxConstraints(maxWidth: _maxContentWidth),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        const _CartHeader(),
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: ZigzagLine.header(),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          child: _logic.isEmpty
                              ? EmptyStateCard(
                                  onAction: widget.onBrowseMaterials)
                              : _buildContent(),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          if (widget.showChrome) ...[
            const Positioned(top: 0, left: 0, right: 0, child: AppTopBar()),
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: AppBottomNav(
                selectedIndex: widget.bottomNavIndex,
                onSelected: widget.onBottomNavSelected,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildContent() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SupplierCard(logic: _logic),
        const SizedBox(height: 16),
        _DeliveryCard(logic: _logic),
        const SizedBox(height: 16),
        _HubAssignmentCard(step: _logic.projectStep),
        const SizedBox(height: 16),
        const _PaymentNote(),
        const SizedBox(height: 16),
        _OrderSummaryCard(logic: _logic),
        const SizedBox(height: 24),
        _ConfirmButton(
          label: 'Confirmer la commande (${formatDA(_logic.total)})',
          loading: _logic.isSubmitting,
          onTap: _confirmOrder,
        ),
        const SizedBox(height: 16),
      ],
    );
  }
}

// ===========================================================================
// Sections (page-specific, so they stay private to this screen)
// ===========================================================================

class _CartHeader extends StatelessWidget {
  const _CartHeader();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(
                  'Mon Panier Chantier',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
                ),
              ),
              const SizedBox(width: 8),
              const AppPill(
                label: 'ÉTAPE 1/2',
                background: AppColors.secondaryFixed,
                foreground: AppColors.onSecondaryFixed,
                letterSpacing: 0.5,
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            children: [
              const Expanded(child: _ProgressSegment(AppColors.primaryContainer)),
              const SizedBox(width: 8),
              const Expanded(
                  child: _ProgressSegment(AppColors.surfaceContainerHigh)),
              const SizedBox(width: 8),
              Text(
                '1. Récapitulatif & Livraison',
                style: AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ProgressSegment extends StatelessWidget {
  const _ProgressSegment(this.color);

  final Color color;

  @override
  Widget build(BuildContext context) => Container(
        height: 6,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppRadius.full),
        ),
      );
}

// ---------------------------------------------------------------------------
// Supplier + material lines
// ---------------------------------------------------------------------------

class _SupplierCard extends StatelessWidget {
  const _SupplierCard({required this.logic});

  final LivraisonLogic logic;

  @override
  Widget build(BuildContext context) {
    final supplier = logic.supplier;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: AppColors.primaryFixed,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                ),
                child: const Icon(Icons.storefront_outlined,
                    size: 18, color: AppColors.primary),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(supplier.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.titleMd
                            .copyWith(color: AppColors.onSurface)),
                    Text(supplier.location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppText.bodySm
                            .copyWith(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
              if (supplier.verified) ...[
                const SizedBox(width: 8),
                const AppPill(
                  label: 'Vérifié',
                  icon: Icons.verified_outlined,
                  background: AppColors.surfaceContainerLow,
                  foreground: AppColors.primaryContainer,
                ),
              ],
            ],
          ),
          for (final line in logic.lines) ...[
            const SizedBox(height: 16),
            _MaterialLine(
              line: line,
              onDecrease: line.canDecrease ? () => logic.decrease(line) : null,
              onIncrease: () => logic.increase(line),
            ),
          ],
        ],
      ),
    );
  }
}

class _MaterialLine extends StatelessWidget {
  const _MaterialLine({
    required this.line,
    required this.onDecrease,
    required this.onIncrease,
  });

  final CartLine line;
  final VoidCallback? onDecrease;
  final VoidCallback? onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(line.name,
                        style: AppText.titleMd
                            .copyWith(color: AppColors.onSurface)),
                    Text.rich(
                      TextSpan(
                        text: '${formatDA(line.unitPrice)} ',
                        style:
                            AppText.labelMd.copyWith(color: AppColors.secondary),
                        children: [
                          TextSpan(
                            text: line.unit,
                            style: AppText.bodySm
                                .copyWith(color: AppColors.onSurfaceVariant),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(formatDA(line.total),
                  style:
                      AppText.headlineSm.copyWith(color: AppColors.onSurface)),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text(line.quantityCaption,
                    style: AppText.bodySm
                        .copyWith(color: AppColors.onSurfaceVariant)),
              ),
              const SizedBox(width: 8),
              QuantityStepper(
                valueText: line.quantityText,
                onDecrease: onDecrease,
                onIncrease: onIncrease,
                decreaseLabel: 'Diminuer ${line.name}',
                increaseLabel: 'Augmenter ${line.name}',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Delivery
// ---------------------------------------------------------------------------

class _DeliveryCard extends StatelessWidget {
  const _DeliveryCard({required this.logic});

  final LivraisonLogic logic;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.local_shipping_outlined,
                        size: 20, color: AppColors.primaryContainer),
                    const SizedBox(width: 4),
                    Flexible(
                      child: Text('Mode de réception',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppText.headlineSm
                              .copyWith(color: AppColors.onSurface)),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              AppPill(
                label: logic.wilayaLabel,
                background: AppColors.surfaceContainerLow,
                foreground: AppColors.secondary,
                style: AppText.weight(AppText.labelSm, 600),
              ),
            ],
          ),
          const SizedBox(height: 8),
          _DestinationBox(logic: logic),
          const SizedBox(height: 12),
          for (var i = 0; i < logic.deliveryOptions.length; i++) ...[
            if (i > 0) const SizedBox(height: 8),
            _deliveryTile(logic.deliveryOptions[i]),
          ],
        ],
      ),
    );
  }

  Widget _deliveryTile(DeliveryOption o) => RadioOptionTile(
        title: o.title,
        subtitle: o.subtitle,
        trailing: formatDA(o.fee),
        trailingColor:
            o.fee > 0 ? AppColors.primary : AppColors.secondary,
        selected: logic.deliveryMode == o.mode,
        onTap: () => logic.selectDelivery(o.mode),
      );
}

class _DestinationBox extends StatelessWidget {
  const _DestinationBox({required this.logic});

  final LivraisonLogic logic;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.primaryFixed30,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.location_on_outlined,
                    size: 24, color: AppColors.primaryContainer),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('CHANTIER DE DESTINATION',
                        style: AppText.labelSm
                            .copyWith(color: AppColors.onSurfaceVariant)),
                    Text(logic.siteTitle,
                        style: AppText.titleMd.copyWith(
                            color: AppColors.onSurface, height: 1.375)),
                    Text(logic.siteSubtitle,
                        style: AppText.bodySm
                            .copyWith(color: AppColors.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(logic.siteNote,
                      style:
                          AppText.labelSm.copyWith(color: AppColors.onSurface)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Hub assignment + payment note
// ---------------------------------------------------------------------------

class _HubAssignmentCard extends StatelessWidget {
  const _HubAssignmentCard({required this.step});

  final ProjectStep step;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.account_tree_outlined,
                  size: 20, color: AppColors.secondary),
              const SizedBox(width: 4),
              Expanded(
                child: Text('Affectation au Hub Projet',
                    style:
                        AppText.headlineSm.copyWith(color: AppColors.onSurface)),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Liez cet approvisionnement pour déduire automatiquement le '
            "montant du lot d'exécution.",
            style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          // TODO: open a picker when the user has several project steps.
          Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: AppColors.secondary,
                    shape: BoxShape.circle,
                  ),
                  child: Text('${step.number}',
                      style: AppText.labelSm
                          .copyWith(color: AppColors.onSecondary)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Étape ${step.number} : ${step.label}',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.titleMd.copyWith(color: AppColors.onSurface),
                  ),
                ),
                const Icon(Icons.expand_more,
                    size: 24, color: AppColors.onSurfaceVariant),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentNote extends StatelessWidget {
  const _PaymentNote();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      color: AppColors.surfaceContainerHigh60,
      shadow: false,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: const BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.payments_outlined,
                size: 18, color: AppColors.tertiaryContainer),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Règlement à la livraison',
                    style: AppText.labelLg.copyWith(color: AppColors.onSurface)),
                Text(
                  'Paiement convenu directement avec le fournisseur sur place '
                  '(Espèces, Chèque certifié ou Virement bancaire).',
                  style:
                      AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Summary + confirm
// ---------------------------------------------------------------------------

class _OrderSummaryCard extends StatelessWidget {
  const _OrderSummaryCard({required this.logic});

  final LivraisonLogic logic;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Synthèse de la commande',
              style: AppText.headlineSm.copyWith(color: AppColors.onSurface)),
          const SizedBox(height: 12),
          _SummaryRow(
            label: 'Sous-total matériaux (${logic.lines.length} lignes)',
            value: formatDA(logic.materialsSubtotal),
          ),
          const SizedBox(height: 8),
          _SummaryRow(
            label: 'Frais de logistique & benne',
            value: formatDA(logic.logisticsFee),
          ),
          Container(
            height: 2,
            margin: const EdgeInsets.symmetric(vertical: 12),
            color: AppColors.surfaceContainer,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Flexible(
                child: Text('TOTAL COMMANDE',
                    style:
                        AppText.headlineSm.copyWith(color: AppColors.onSurface)),
              ),
              const SizedBox(width: 8),
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(formatAmount(logic.total),
                      style: AppText.currencyStat
                          .copyWith(color: AppColors.primary)),
                  const SizedBox(width: 4),
                  Text('DA',
                      style: AppText.weight(AppText.titleMd, 700)
                          .copyWith(color: AppColors.primary)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),
          _BudgetImpact(logic: logic),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(label,
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant)),
        ),
        const SizedBox(width: 8),
        Text(value,
            style: AppText.weight(AppText.bodyMd, 500)
                .copyWith(color: AppColors.onSurface)),
      ],
    );
  }
}

class _BudgetImpact extends StatelessWidget {
  const _BudgetImpact({required this.logic});

  final LivraisonLogic logic;

  @override
  Widget build(BuildContext context) {
    final over = logic.overBudget;
    final fg = over ? AppColors.error : AppColors.onSecondaryFixedVariant;

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.secondaryFixed30,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(
                child: Text('Impact budget restant',
                    style: AppText.labelMd.copyWith(color: fg)),
              ),
              const SizedBox(width: 8),
              Text(formatDA(logic.remainingBudget),
                  style: AppText.weight(AppText.labelMd, 700)
                      .copyWith(color: fg)),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.full),
            child: Container(
              height: 8,
              color: AppColors.surfaceContainerHighest,
              alignment: Alignment.centerLeft,
              child: FractionallySizedBox(
                widthFactor: logic.remainingBudgetRatio,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: AppColors.secondaryContainer,
                    borderRadius: BorderRadius.circular(AppRadius.full),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            over
                ? "Cette commande dépasse le budget alloué à l'étape "
                    '${logic.projectStep.label}.'
                : 'Reste ${logic.remainingBudgetPercent}% du budget alloué à '
                    "l'étape ${logic.projectStep.label}.",
            style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

class _ConfirmButton extends StatelessWidget {
  const _ConfirmButton({
    required this.label,
    required this.onTap,
    required this.loading,
  });

  final String label;
  final VoidCallback onTap;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: loading ? null : onTap,
      pressedScale: 0.99,
      child: Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: AppColors.tertiaryContainer,
          borderRadius: BorderRadius.circular(AppRadius.full),
          boxShadow: AppShadows.md,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (loading)
              const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                    strokeWidth: 2, color: AppColors.onTertiary),
              )
            else ...[
              Flexible(
                child: Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppText.labelLg.copyWith(color: AppColors.onTertiary)),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.arrow_forward,
                  size: 20, color: AppColors.onTertiary),
            ],
          ],
        ),
      ),
    );
  }
}
