import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'package:binamarket/core/constants/algeria_wilayas.dart';
import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/delivery/data/repositories/delivery_repository.dart';
import 'package:binamarket/features/delivery/logic/delivery_cubit.dart';
import 'package:binamarket/features/delivery/logic/delivery_state.dart';
import 'package:binamarket/features/delivery/logic/delivery_helpers.dart';
import 'package:binamarket/features/projects/data/repositories/projects_repository.dart';
import 'package:binamarket/features/projects/logic/projects_cubit.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class DeliveryScreen extends StatefulWidget {
  const DeliveryScreen({
    super.key,
    this.onViewProject,
    this.onBrowseMaterials,
    this.hasActiveProject = true,
    this.onCreateProject,
  });

  final VoidCallback? onViewProject;
  final VoidCallback? onBrowseMaterials;
  final bool hasActiveProject;
  final VoidCallback? onCreateProject;

  @override
  State<DeliveryScreen> createState() => _DeliveryScreenState();
}

class _DeliveryScreenState extends State<DeliveryScreen> {
  static final Map<int, String> _wilayaNameByCode = {
    for (final w in algeriaWilayas) int.parse(w.code): w.name,
  };

  final TextEditingController _addressController = TextEditingController();
  String _lastPaymentMethodKey = 'cash';

  @override
  void dispose() {
    _addressController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedSummary =
        context.select((ProjectsCubit c) => c.state.selectedSummary);
    return BlocConsumer<OrdersCubit, OrdersState>(
      listenWhen: (prev, curr) {
        final placed = curr.lastPlacedOrderId != null &&
            prev.lastPlacedOrderId != curr.lastPlacedOrderId;
        final failed = curr.status == OrdersStatus.failure &&
            curr.errorCode != OrdersErrorCode.none &&
            curr.errorCode != prev.errorCode;
        return placed || failed;
      },
      listener: (context, state) async {
        if (state.lastPlacedOrderId != null) {
          final orderNumber = state.lastOrderNumber;
          final placedOrder =
              state.orderHistory.isNotEmpty ? state.orderHistory.first : null;
          final isDirect =
              (placedOrder?.deliveryMethod ?? state.deliveryMethod) == 'direct';
          final location =
              (placedOrder?.address != null && placedOrder!.address!.isNotEmpty)
                  ? placedOrder.address!
                  : (_wilayaNameByCode[state.selectedWilayaCode] ??
                      AppLocalizations.of(context).commonAlgeria);
          final total = (placedOrder?.total ?? state.orderTotal).round();
          context.read<OrdersCubit>().clearLastPlacedOrderId();
          await _showConfirmation(
            orderNumber: orderNumber,
            isDirect: isDirect,
            location: location,
            total: total,
            paymentMethodKey: _lastPaymentMethodKey,
          );
        } else if (state.status == OrdersStatus.failure &&
            state.errorCode != OrdersErrorCode.none) {
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                behavior: SnackBarBehavior.floating,
                backgroundColor: AppColors.mineral,
                content: Text(DisplayLabels.ordersError(context, state.errorCode)),
              ),
            );
        }
      },
      builder: (context, state) {
        if (state.status == OrdersStatus.loading && state.items.isEmpty) {
          return const Scaffold(
            backgroundColor: AppColors.surface,
            body: Center(child: CircularProgressIndicator()),
          );
        }
        return Scaffold(
          backgroundColor: AppColors.surface,
          body: SafeArea(
            child: (!widget.hasActiveProject || state.isEmpty)
                ? _buildEmptyCart()
                : _buildCart(state, selectedSummary),
          ),
        );
      },
    );
  }

  Widget _buildCart(OrdersState state, ProjectSummary? summary) {
    final isLoading = state.status == OrdersStatus.loading;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProgressHeader(),
          const SizedBox(height: 16),
          _buildSupplierCard(state),
          const SizedBox(height: 16),
          _buildDeliveryCard(state),
          const SizedBox(height: 16),
          _buildProjectHubCard(summary),
          const SizedBox(height: 12),
          _buildPaymentNote(),
          const SizedBox(height: 16),
          _buildOrderSummary(state, summary),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: isLoading ? null : () => _showPaymentMethodSheet(state),
            icon: const Icon(Icons.arrow_forward, size: 20),
            label: Text(
              AppLocalizations.of(context).deliveryConfirmOrderBtn(
                DisplayLabels.formatNumber(context, state.orderTotal.round()),
              ),
            ),
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.terracotta,
              foregroundColor: AppColors.white,
              minimumSize: const Size.fromHeight(52),
              textStyle: Theme.of(context).textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressHeader() {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.deliveryMySiteCart,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            _pill(l10n.deliveryStep1Of2, background: AppColors.ochreFixed),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _progressSegment(active: true)),
            const SizedBox(width: 8),
            Expanded(child: _progressSegment(active: false)),
            const SizedBox(width: 8),
            Flexible(
              flex: 2,
              child: Text(
                l10n.deliverySummaryStepLabel,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: AppColors.muted),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _progressSegment({required bool active}) => Container(
    height: 6,
    decoration: BoxDecoration(
      color: active ? AppColors.casbah : AppColors.surfaceHigh,
      borderRadius: BorderRadius.circular(8),
    ),
  );

  Widget _buildSupplierCard(OrdersState state) {
    final l10n = AppLocalizations.of(context);
    final supplierName = state.items.isNotEmpty
        ? state.items.first.supplierName
        : l10n.deliverySupplierFallback;
    final wName = _wilayaNameByCode[state.selectedWilayaCode] ?? l10n.commonAlgeria;
    return _card(
      child: Column(
        children: [
          Row(
            children: [
              _iconTile(Icons.storefront, background: AppColors.surfaceHigh),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supplierName,
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      l10n.deliveryWilayaLabel(wName),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill(
                l10n.deliveryVerified,
                background: AppColors.surfaceLow,
                foreground: AppColors.casbah,
                icon: Icons.verified,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...state.items.map(
            (line) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildCartItem(line),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartLineItem line) {
    final cubit = context.read<OrdersCubit>();
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      line.productName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${DisplayLabels.formatCurrency(context, line.item.unitPrice)} / ${line.unit}',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: AppColors.terracottaDeep),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                DisplayLabels.formatCurrency(context, line.lineTotal),
                style: Theme.of(context).textTheme.titleMedium
                    ?.copyWith(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  AppLocalizations.of(context).deliveryQuantity,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ),
              _quantityButton(
                icon: Icons.remove,
                label: 'Decrease ${line.productName}',
                onPressed: () => cubit.decrementItem(line),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${line.item.quantity} ${line.unit}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              _quantityButton(
                icon: Icons.add,
                label: 'Increase ${line.productName}',
                primary: true,
                onPressed: () => cubit.incrementItem(line),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _quantityButton({
    required IconData icon,
    required String label,
    required VoidCallback onPressed,
    bool primary = false,
  }) {
    return Semantics(
      button: true,
      label: label,
      child: Material(
        color: primary ? AppColors.casbah : AppColors.surfaceContainer,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 36,
            height: 36,
            child: Icon(
              icon,
              size: 18,
              color: primary ? AppColors.white : AppColors.onSurface,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDeliveryCard(OrdersState state) {
    final l10n = AppLocalizations.of(context);
    final cubit = context.read<OrdersCubit>();
    final wCode = state.selectedWilayaCode ?? 35;
    final wCodeStr = wCode.toString().padLeft(2, '0');
    final wName = _wilayaNameByCode[wCode] ?? l10n.commonAlgeria;
    String communeName = '';
    for (final c in state.communes) {
      if (c.id == state.selectedCommuneId) {
        communeName = ', ${DisplayLabels.communeName(context, c)}';
        break;
      }
    }
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const Icon(Icons.local_shipping, color: AppColors.casbah),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.deliveryMethodTitle,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _pill(
                wName,
                background: AppColors.surfaceLow,
                foreground: AppColors.terracottaDeep,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.surfaceHigh.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.location_on, color: AppColors.casbah),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.deliveryDestinationSite,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '${l10n.deliveryWilayaLabel('$wCodeStr - $wName')}$communeName',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          if (state.communes.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            DropdownButton<int>(
                              isExpanded: true,
                              value: state.selectedCommuneId,
                              underline: const SizedBox.shrink(),
                              items: state.communes
                                  .map(
                                    (c) => DropdownMenuItem<int>(
                                      value: c.id,
                                      child: Text(DisplayLabels.communeName(context, c)),
                                    ),
                                  )
                                  .toList(),
                              onChanged: cubit.selectCommune,
                            ),
                          ],
                          TextField(
                            controller: _addressController,
                            onChanged: cubit.setAddress,
                            decoration: InputDecoration(
                              hintText: l10n.deliveryAddressHint,
                              border: InputBorder.none,
                              isDense: true,
                            ),
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                _pill(
                  state.wilayaDeliveryAvailable
                      ? l10n.deliveryTruckAvailable
                      : l10n.deliveryWilayaUnavailable,
                  background: AppColors.white,
                  icon: Icons.circle,
                  iconSize: 8,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          RadioGroup<DeliveryMethod>(
            groupValue: state.deliveryMethod == 'pickup'
                ? DeliveryMethod.pickup
                : DeliveryMethod.direct,
            onChanged: (value) {
              if (value != null) {
                cubit.selectDeliveryMethod(
                  value == DeliveryMethod.pickup ? 'pickup' : 'direct',
                );
              }
            },
            child: Column(
              children: [
                _deliveryOption(
                  state: state,
                  method: DeliveryMethod.direct,
                  title: l10n.deliveryDirectTitle,
                  detail: l10n.deliveryDirectDetail,
                  price: DisplayLabels.formatCurrency(context, state.wilayaDeliveryFee),
                ),
                const SizedBox(height: 8),
                _deliveryOption(
                  state: state,
                  method: DeliveryMethod.pickup,
                  title: l10n.deliveryPickupTitle,
                  detail: l10n.deliveryPickupDetail(wName),
                  price: l10n.deliveryFreePrice,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deliveryOption({
    required OrdersState state,
    required DeliveryMethod method,
    required String title,
    required String detail,
    required String price,
  }) {
    final selected =
        (state.deliveryMethod == 'pickup'
            ? DeliveryMethod.pickup
            : DeliveryMethod.direct) ==
        method;
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.read<OrdersCubit>().selectDeliveryMethod(
              method == DeliveryMethod.pickup ? 'pickup' : 'direct',
            ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          child: Row(
            children: [
              Radio<DeliveryMethod>(
                value: method,
                activeColor: AppColors.casbah,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall),
                    const SizedBox(height: 2),
                    Text(
                      detail,
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                price,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                  color: selected ? AppColors.casbah : AppColors.terracotta,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProjectHubCard(ProjectSummary? summary) {
    final l10n = AppLocalizations.of(context);
    final rawPhase = summary?.activePhaseName;
    final phaseLabel = rawPhase != null
        ? DisplayLabels.phaseName(context, rawPhase)
        : l10n.deliveryActivePhaseFallback;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_tree, color: AppColors.terracotta),
              const SizedBox(width: 8),
              Text(
                l10n.deliveryAssignProjectHub,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            l10n.deliveryAssignProjectDesc,
            style: Theme.of(context).textTheme.bodySmall
                ?.copyWith(color: AppColors.muted),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.surfaceLow,
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 12,
                  backgroundColor: AppColors.ochre,
                  child: Text(
                    '2',
                    style: Theme.of(context).textTheme.labelSmall
                        ?.copyWith(color: AppColors.white),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    phaseLabel,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
                const Icon(Icons.expand_more, color: AppColors.muted),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPaymentNote() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surfaceHigh.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _iconTile(
            Icons.payments,
            background: AppColors.white,
            foreground: AppColors.terracotta,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context).deliveryPaymentOnDeliveryTitle,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  AppLocalizations.of(context).deliveryPaymentOnDeliveryDesc,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderSummary(OrdersState state, ProjectSummary? summary) {
    final l10n = AppLocalizations.of(context);
    final totalBudget = summary?.project.totalBudget ?? 0.0;
    final remaining = summary != null
        ? (summary.remainingBudget - state.orderTotal)
            .clamp(0.0, totalBudget)
        : 0.0;
    final ratio = totalBudget > 0 ? (remaining / totalBudget).clamp(0.0, 1.0) : 0.0;
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.deliveryOrderSummary,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _summaryRow(
            l10n.deliveryMaterialsSubtotal(state.itemCount),
            DisplayLabels.formatCurrency(context, state.materialsSubtotal),
          ),
          const SizedBox(height: 8),
          _summaryRow(
            l10n.deliveryLogisticsFee,
            DisplayLabels.formatCurrency(context, state.deliveryCost),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.surfaceContainer),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.deliveryOrderTotal,
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                DisplayLabels.formatCurrency(context, state.orderTotal),
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: AppColors.casbah,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.ochreFixed.withValues(alpha: 0.35),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.deliveryRemainingImpact,
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.terracottaDeep),
                      ),
                    ),
                    Text(
                      DisplayLabels.formatCurrency(context, remaining),
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: ratio,
                    minHeight: 8,
                    backgroundColor: AppColors.surfaceContainer,
                    color: AppColors.ochre,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Text(
                    l10n.deliveryBudgetRemainsPct((ratio * 100).round()),
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: AppColors.muted),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryRow(String label, String value) {
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium
                ?.copyWith(color: AppColors.muted),
          ),
        ),
        Text(value, style: Theme.of(context).textTheme.bodyMedium),
      ],
    );
  }

  Widget _buildEmptyCart() {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.shopping_basket_outlined,
                size: 52,
                color: AppColors.casbah,
              ),
              const SizedBox(height: 14),
              Text(
                widget.hasActiveProject
                    ? l10n.deliveryCartEmptyTitle
                    : l10n.deliveryNoProjectTitle,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                widget.hasActiveProject
                    ? l10n.deliveryCartEmptyDesc
                    : l10n.deliveryNoProjectDesc,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              if (!widget.hasActiveProject && widget.onCreateProject != null)
                FilledButton.icon(
                  onPressed: widget.onCreateProject,
                  icon: const Icon(Icons.add),
                  label: Text(l10n.trackCreateFirstProject),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.terracotta,
                    foregroundColor: AppColors.white,
                    shape: const StadiumBorder(),
                  ),
                )
              else
                OutlinedButton.icon(
                  onPressed:
                      widget.onBrowseMaterials ??
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(l10n.deliveryBrowseHint),
                        ),
                      );
                    },
                icon: const Icon(Icons.storefront),
                label: Text(l10n.deliveryBrowseMaterials),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPaymentMethodSheet(OrdersState state) async {
    String selectedMethod = 'edahabia'; // 'edahabia' | 'cib' | 'cash'
    final formKey = GlobalKey<FormState>();
    final ripController = TextEditingController();
    final holderController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    final (String, String)? result = await showModalBottomSheet<(String, String)>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        final textTheme = Theme.of(sheetContext).textTheme;
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final needsCard =
                selectedMethod == 'edahabia' || selectedMethod == 'cib';

            return SafeArea(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  20,
                  14,
                  20,
                  20 + MediaQuery.of(ctx).viewInsets.bottom,
                ),
                child: SingleChildScrollView(
                  child: Form(
                    key: formKey,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Center(
                          child: Container(
                            width: 44,
                            height: 5,
                            decoration: BoxDecoration(
                              color: AppColors.surfaceContainer,
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Text(
                          l10n.deliveryChoosePayment,
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 19,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l10n.deliveryTotalToPay(
                            DisplayLabels.formatNumber(sheetContext, state.orderTotal.round()),
                          ),
                          style: textTheme.bodyMedium?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 16),

                        _paymentOptionTile(
                          textTheme,
                          selected: selectedMethod == 'edahabia',
                          icon: Icons.credit_card,
                          accentColor: const Color(0xFFD9A066),
                          title: l10n.deliveryEdahabiaTitle,
                          subtitle: l10n.deliveryEdahabiaSub,
                          onTap: () =>
                              setSheetState(() => selectedMethod = 'edahabia'),
                        ),
                        const SizedBox(height: 10),
                        _paymentOptionTile(
                          textTheme,
                          selected: selectedMethod == 'cib',
                          icon: Icons.account_balance,
                          accentColor: AppColors.casbah,
                          title: l10n.deliveryCibTitle,
                          subtitle: l10n.deliveryCibSub,
                          onTap: () =>
                              setSheetState(() => selectedMethod = 'cib'),
                        ),
                        const SizedBox(height: 10),
                        _paymentOptionTile(
                          textTheme,
                          selected: selectedMethod == 'cash',
                          icon: Icons.payments_outlined,
                          accentColor: AppColors.olive,
                          title: l10n.deliveryCashTitle,
                          subtitle: l10n.deliveryCashSub,
                          onTap: () =>
                              setSheetState(() => selectedMethod = 'cash'),
                        ),

                        if (needsCard) ...[
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.all(14),
                            decoration: BoxDecoration(
                              color: AppColors.surfaceLow,
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  selectedMethod == 'edahabia'
                                      ? l10n.deliveryEdahabiaDetails
                                      : l10n.deliveryCibDetails,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: AppColors.onSurface,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: ripController,
                                  keyboardType: TextInputType.number,
                                  decoration: _paymentInputDeco(
                                    l10n.deliveryCardRipHint,
                                    Icons.numbers,
                                  ),
                                  validator: (v) {
                                    final cleaned =
                                        (v ?? '').replaceAll(' ', '');
                                    if (cleaned.length < 12) {
                                      return l10n.deliveryCardRipError;
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: holderController,
                                  decoration: _paymentInputDeco(
                                    l10n.deliveryCardHolderHint,
                                    Icons.person_outline,
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? l10n.deliveryCardHolderError
                                          : null,
                                ),
                                const SizedBox(height: 10),
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: expiryController,
                                        keyboardType: TextInputType.datetime,
                                        decoration: _paymentInputDeco(
                                          l10n.deliveryCardExpiryHint,
                                          Icons.calendar_today,
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().length < 4)
                                                ? l10n.deliveryCardExpiryHint
                                                : null,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: TextFormField(
                                        controller: cvvController,
                                        keyboardType: TextInputType.number,
                                        obscureText: true,
                                        decoration: _paymentInputDeco(
                                          l10n.deliveryCardCvvHint,
                                          Icons.lock_outline,
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().length < 3)
                                                ? l10n.deliveryCardCvvError
                                                : null,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ] else ...[
                          const SizedBox(height: 14),
                          Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppColors.oliveTint,
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                const Icon(
                                  Icons.verified_user,
                                  color: AppColors.olive,
                                  size: 18,
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    l10n.deliveryCashNote,
                                    style: textTheme.bodySmall?.copyWith(
                                      color: AppColors.onSurface,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                        const SizedBox(height: 18),
                        FilledButton.icon(
                          onPressed: () {
                            if (needsCard &&
                                !(formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            Navigator.of(sheetContext).pop((selectedMethod, selectedMethod));
                          },
                          icon: const Icon(Icons.check_circle_outline),
                          label: Text(
                            needsCard
                                ? l10n.deliveryPayConfirmBtn(
                                    DisplayLabels.formatNumber(sheetContext, state.orderTotal.round()),
                                  )
                                : l10n.deliveryConfirmCashBtn,
                          ),
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.terracotta,
                            foregroundColor: AppColors.white,
                            minimumSize: const Size.fromHeight(50),
                            shape: const StadiumBorder(),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );

    ripController.dispose();
    holderController.dispose();
    expiryController.dispose();
    cvvController.dispose();

    if (result != null && mounted) {
      final (_, methodKey) = result;
      _lastPaymentMethodKey = methodKey;
      await context.read<OrdersCubit>().placeOrder(paymentMethod: methodKey);
    }
  }

  Widget _paymentOptionTile(
    TextTheme textTheme, {
    required bool selected,
    required IconData icon,
    required Color accentColor,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: selected ? AppColors.surfaceLow : AppColors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? AppColors.casbah : AppColors.surfaceContainer,
            width: selected ? 1.8 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: accentColor.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accentColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: textTheme.titleSmall?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: textTheme.bodySmall?.copyWith(color: AppColors.muted),
                  ),
                ],
              ),
            ),
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: selected ? AppColors.casbah : AppColors.outline,
            ),
          ],
        ),
      ),
    );
  }

  InputDecoration _paymentInputDeco(String hint, IconData icon) {
    return InputDecoration(
      hintText: hint,
      filled: true,
      fillColor: AppColors.white,
      prefixIcon: Icon(icon, size: 18, color: AppColors.outline),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    );
  }

  Future<void> _showConfirmation({
    required String orderNumber,
    required bool isDirect,
    required String location,
    required int total,
    String paymentMethodKey = 'cash',
  }) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        final l10n = AppLocalizations.of(sheetContext);
        final paymentLabel = DisplayLabels.paymentMethod(sheetContext, paymentMethodKey);
        return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 5,
                decoration: BoxDecoration(
                  color: AppColors.surfaceHigh,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 22),
              CircleAvatar(
                radius: 36,
                backgroundColor: AppColors.surfaceLow,
                child: const Icon(
                  Icons.apartment,
                  size: 38,
                  color: AppColors.casbah,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                l10n.deliveryOrderSentTitle,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              _pill(
                l10n.deliveryOrderConfirmedBadge(orderNumber),
                background: AppColors.surfaceLow,
                foreground: AppColors.casbah,
                icon: Icons.receipt_long,
              ),
              const SizedBox(height: 12),
              Text(
                l10n.deliveryOrderSentDesc,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.surfaceLow,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    _summaryRow(
                      l10n.deliveryEstDateLabel,
                      isDirect
                          ? l10n.deliveryEstDateDirect
                          : l10n.deliveryEstDatePickup,
                    ),
                    const SizedBox(height: 10),
                    _summaryRow(l10n.deliveryLocationLabel, location),
                    const SizedBox(height: 10),
                    _summaryRow(l10n.deliveryPaymentMethodLabel, paymentLabel),
                    const SizedBox(height: 10),
                    _summaryRow(
                      l10n.deliveryTotalDueLabel,
                      DisplayLabels.formatCurrency(sheetContext, total),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: () {
                    Navigator.of(sheetContext).pop();
                    widget.onViewProject?.call();
                  },
                  icon: const Icon(Icons.architecture),
                  label: Text(l10n.deliveryViewInTracker),
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.casbah,
                    foregroundColor: AppColors.white,
                    minimumSize: const Size.fromHeight(50),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(sheetContext).pop(),
                  child: Text(l10n.deliveryContinueShopping),
                ),
              ),
            ],
          ),
        ),
      );
      },
    );
  }

  Widget _card({required Widget child}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: AppColors.mineral.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _iconTile(
    IconData icon, {
    required Color background,
    Color foreground = AppColors.casbah,
  }) {
    return Container(
      width: 34,
      height: 34,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: 19, color: foreground),
    );
  }

  Widget _pill(
    String text, {
    required Color background,
    Color foreground = AppColors.onSurface,
    IconData? icon,
    double iconSize = 14,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: iconSize, color: foreground),
            const SizedBox(width: 4),
          ],
          Flexible(
            child: Text(
              text,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: foreground, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
