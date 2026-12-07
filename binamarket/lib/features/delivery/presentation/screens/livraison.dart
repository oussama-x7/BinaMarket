import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/delivery/logic/livraisonLogic.dart';

class Livraison extends StatefulWidget {
  const Livraison({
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
  State<Livraison> createState() => _LivraisonState();
}

class _LivraisonState extends State<Livraison> {
  final LivraisonLogic _logic = LivraisonLogic();

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _logic,
      builder: (context, _) => Scaffold(
        backgroundColor: AppColors.surface,
        body: SafeArea(
          child: (!widget.hasActiveProject || _logic.isEmpty)
              ? _buildEmptyCart()
              : _buildCart(),
        ),
      ),
    );
  }

  Widget _buildCart() {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _buildProgressHeader(),
          const SizedBox(height: 16),
          _buildSupplierCard(),
          const SizedBox(height: 16),
          _buildDeliveryCard(),
          const SizedBox(height: 16),
          _buildProjectHubCard(),
          const SizedBox(height: 12),
          _buildPaymentNote(),
          const SizedBox(height: 16),
          _buildOrderSummary(),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _showPaymentMethodSheet,
            icon: const Icon(Icons.arrow_forward, size: 20),
            label: Text(
              'Confirm Order (${_formatAmount(_logic.orderTotal)} DA)',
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
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'My Site Cart',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            _pill('STEP 1/2', background: AppColors.ochreFixed),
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
                '1. Summary & Delivery',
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

  Widget _buildSupplierCard() {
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
                      'Matériaux Mitidja & Fils',
                      style: Theme.of(context).textTheme.titleMedium,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      'Zemmouri Depot, Boumerdès',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill(
                'Verified',
                background: AppColors.surfaceLow,
                foreground: AppColors.casbah,
                icon: Icons.verified,
              ),
            ],
          ),
          const SizedBox(height: 14),
          ..._logic.items.map(
            (item) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _buildCartItem(item),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCartItem(CartItem item) {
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
                      item.name,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_formatAmount(item.price)} DA / ${item.unit}',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(color: AppColors.terracottaDeep),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${_formatAmount(item.total)} DA',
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
                  item.quantityLabel,
                  style: Theme.of(context).textTheme.bodySmall
                      ?.copyWith(color: AppColors.muted),
                ),
              ),
              _quantityButton(
                icon: Icons.remove,
                label: 'Decrease ${item.name}',
                onPressed: () => _logic.decreaseQuantity(item),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${item.quantity} ${item.unit == 'bag' ? 'bags' : 'm³'}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              _quantityButton(
                icon: Icons.add,
                label: 'Increase ${item.name}',
                primary: true,
                onPressed: () => _logic.increaseQuantity(item),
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

  Widget _buildDeliveryCard() {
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
                  'Delivery Method',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              _pill(
                'Boumerdès',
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
                            'DESTINATION SITE',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Wilaya 35 - Boumerdès, Zemmouri',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'Site Lot B-14 (Individual Villa)',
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
                  '15t dump truck delivery available',
                  background: AppColors.white,
                  icon: Icons.circle,
                  iconSize: 8,
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          RadioGroup<DeliveryMethod>(
            groupValue: _logic.deliveryMethod,
            onChanged: (value) {
              if (value != null) _logic.selectDeliveryMethod(value);
            },
            child: Column(
              children: [
                _deliveryOption(
                  method: DeliveryMethod.direct,
                  title: 'Direct site delivery',
                  detail: 'Estimated time: 24 to 48h',
                  price: '${_formatAmount(LivraisonLogic.deliveryPrice)} DA',
                ),
                const SizedBox(height: 8),
                _deliveryOption(
                  method: DeliveryMethod.pickup,
                  title: 'Supplier pickup',
                  detail: 'Zemmouri Depot • Ready in 4h',
                  price: '0 DA',
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _deliveryOption({
    required DeliveryMethod method,
    required String title,
    required String detail,
    required String price,
  }) {
    final selected = _logic.deliveryMethod == method;
    return Material(
      color: AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => _logic.selectDeliveryMethod(method),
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

  Widget _buildProjectHubCard() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.account_tree, color: AppColors.terracotta),
              const SizedBox(width: 8),
              Text(
                'Assign to Project Hub',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Link this supply order to automatically deduct the amount from the execution phase.',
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
                    'Phase 2: Structural Work',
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
                  'Payment on Delivery',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  'Payment arranged directly with the supplier on-site (Cash, Certified Check, or Bank Transfer).',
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

  Widget _buildOrderSummary() {
    return _card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Order Summary',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _summaryRow(
            'Materials subtotal (${_logic.itemCount} items)',
            '${_formatAmount(_logic.materialsSubtotal)} DA',
          ),
          const SizedBox(height: 8),
          _summaryRow(
            'Logistics & truck fee',
            '${_formatAmount(_logic.deliveryCost)} DA',
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: AppColors.surfaceContainer),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'ORDER TOTAL',
                  style: Theme.of(context).textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ),
              Text(
                '${_formatAmount(_logic.orderTotal)} DA',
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
                        'Remaining budget impact',
                        style: Theme.of(context).textTheme.labelMedium
                            ?.copyWith(color: AppColors.terracottaDeep),
                      ),
                    ),
                    Text(
                      '${_formatAmount(_logic.remainingBudget)} DA',
                      style: Theme.of(context).textTheme.labelMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: _logic.remainingBudgetRatio,
                    minHeight: 8,
                    backgroundColor: AppColors.surfaceContainer,
                    color: AppColors.ochre,
                  ),
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    '${(_logic.remainingBudgetRatio * 100).round()}% of the Structural Work phase budget remains.',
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
                    ? 'Your cart is empty'
                    : 'No active project yet',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                widget.hasActiveProject
                    ? 'Select the aggregates, binders, and steel needed for your floor slab.'
                    : 'Create a construction project first to order materials and schedule deliveries to your site.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              if (!widget.hasActiveProject && widget.onCreateProject != null)
                FilledButton.icon(
                  onPressed: widget.onCreateProject,
                  icon: const Icon(Icons.add),
                  label: const Text('Create First Project'),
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
                        const SnackBar(
                          content: Text(
                            'Browse the marketplace to add materials.',
                          ),
                        ),
                      );
                    },
                icon: const Icon(Icons.storefront),
                label: const Text('Browse Materials'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPaymentMethodSheet() async {
    String selectedMethod = 'edahabia'; // 'edahabia' | 'cib' | 'cash'
    final formKey = GlobalKey<FormState>();
    final ripController = TextEditingController();
    final holderController = TextEditingController();
    final expiryController = TextEditingController();
    final cvvController = TextEditingController();

    final String? chosenLabel = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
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
                          'Choose Payment Method',
                          style: textTheme.headlineSmall?.copyWith(
                            fontSize: 19,
                            color: AppColors.onSurface,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Total to pay: ${_formatAmount(_logic.orderTotal)} DA',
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
                          title: 'Edahabia (Algérie Poste)',
                          subtitle: 'Pay with your Edahabia card / RIP',
                          onTap: () =>
                              setSheetState(() => selectedMethod = 'edahabia'),
                        ),
                        const SizedBox(height: 10),
                        _paymentOptionTile(
                          textTheme,
                          selected: selectedMethod == 'cib',
                          icon: Icons.account_balance,
                          accentColor: AppColors.casbah,
                          title: 'CIB Bank Card',
                          subtitle: 'Pay with your Algerian CIB card / RIP',
                          onTap: () =>
                              setSheetState(() => selectedMethod = 'cib'),
                        ),
                        const SizedBox(height: 10),
                        _paymentOptionTile(
                          textTheme,
                          selected: selectedMethod == 'cash',
                          icon: Icons.payments_outlined,
                          accentColor: AppColors.olive,
                          title: 'Cash on Delivery (By Hand)',
                          subtitle: 'Pay in cash when materials arrive on site',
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
                                      ? 'Edahabia Card & RIP Details'
                                      : 'CIB Card & RIP Details',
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
                                    'RIP / Card Number (16–20 digits)',
                                    Icons.numbers,
                                  ),
                                  validator: (v) {
                                    final cleaned =
                                        (v ?? '').replaceAll(' ', '');
                                    if (cleaned.length < 12) {
                                      return 'Enter a valid card or RIP number';
                                    }
                                    return null;
                                  },
                                ),
                                const SizedBox(height: 10),
                                TextFormField(
                                  controller: holderController,
                                  decoration: _paymentInputDeco(
                                    'Cardholder Full Name',
                                    Icons.person_outline,
                                  ),
                                  validator: (v) =>
                                      (v == null || v.trim().isEmpty)
                                          ? 'Enter cardholder name'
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
                                          'MM/YY',
                                          Icons.calendar_today,
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().length < 4)
                                                ? 'MM/YY'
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
                                          'CVV',
                                          Icons.lock_outline,
                                        ),
                                        validator: (v) =>
                                            (v == null || v.trim().length < 3)
                                                ? '3 digits'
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
                                    'Pay in cash directly upon unloading and quality verification at your site.',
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
                            final label = switch (selectedMethod) {
                              'edahabia' => 'Edahabia Card / RIP',
                              'cib' => 'CIB Bank Card / RIP',
                              _ => 'Cash on Delivery (By Hand)',
                            };
                            Navigator.of(sheetContext).pop(label);
                          },
                          icon: const Icon(Icons.check_circle_outline),
                          label: Text(
                            needsCard
                                ? 'Pay & Confirm (${_formatAmount(_logic.orderTotal)} DA)'
                                : 'Confirm Cash Order',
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

    if (chosenLabel != null && mounted) {
      await _showConfirmation(paymentLabel: chosenLabel);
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
    String paymentLabel = 'Cash on Delivery (By Hand)',
  }) async {
    _logic.confirmOrder();
    if (!_logic.isOrderConfirmed) return;

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) => SafeArea(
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
                'Order Sent Successfully!',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              _pill(
                '${_logic.orderNumber} • Sent to Matériaux Mitidja',
                background: AppColors.surfaceLow,
                foreground: AppColors.casbah,
                icon: Icons.receipt_long,
              ),
              const SizedBox(height: 12),
              Text(
                'The preparation slip has been sent to the depot. The logistics manager will call you to confirm truck access.',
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
                      'Estimated delivery date',
                      _logic.deliveryMethod == DeliveryMethod.direct
                          ? 'Tomorrow, 08:30 - 11:30'
                          : 'Pickup within 4h',
                    ),
                    const SizedBox(height: 10),
                    _summaryRow('Location', 'Zemmouri Lot B-14'),
                    const SizedBox(height: 10),
                    _summaryRow('Payment method', paymentLabel),
                    const SizedBox(height: 10),
                    _summaryRow(
                      'Total due',
                      '${_formatAmount(_logic.orderTotal)} DA',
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
                  label: const Text('View in Project Tracker'),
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
                  child: const Text('Continue Shopping'),
                ),
              ),
            ],
          ),
        ),
      ),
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

  String _formatAmount(int amount) {
    final digits = amount.toString();
    final formatted = StringBuffer();
    for (var index = 0; index < digits.length; index++) {
      if (index > 0 && (digits.length - index) % 3 == 0) {
        formatted.write(' ');
      }
      formatted.write(digits[index]);
    }
    return formatted.toString();
  }
}
