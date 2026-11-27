import 'package:flutter/material.dart';

import '../theme/colors.dart';
import 'livraisonLogic.dart';

class Livraison extends StatefulWidget {
  const Livraison({super.key, this.onViewProject, this.onBrowseMaterials});

  final VoidCallback? onViewProject;
  final VoidCallback? onBrowseMaterials;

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
        appBar: _buildAppBar(),
        body: _logic.isEmpty ? _buildEmptyCart() : _buildCart(),
        bottomNavigationBar: _buildBottomNavigation(),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 16,
      title: Row(
        children: [
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.surfaceLow,
                borderRadius: BorderRadius.circular(28),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.account_balance_outlined,
                    color: AppColors.casbah,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      'Villa – Boumerdès',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  const SizedBox(width: 4),
                  const Icon(Icons.expand_more, size: 18),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          _pill('35 W', background: AppColors.ochreFixed),
        ],
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {},
          icon: const Icon(Icons.notifications_none, color: AppColors.muted),
        ),
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary,
            child: const Icon(Icons.person, size: 18, color: AppColors.white),
          ),
        ),
      ],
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
            onPressed: _showConfirmation,
            icon: const Icon(Icons.arrow_forward, size: 20),
            label: Text(
              'Confirmer la commande (${_formatAmount(_logic.orderTotal)} DA)',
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
                'Mon Panier Chantier',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
            _pill('ÉTAPE 1/2', background: AppColors.ochreFixed),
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
                '1. Récapitulatif & Livraison',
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
                      'Dépôt Zemmouri, Boumerdès',
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: AppColors.muted),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              _pill(
                'Vérifié',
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
                label: 'Diminuer ${item.name}',
                onPressed: () => _logic.decreaseQuantity(item),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10),
                child: Text(
                  '${item.quantity} ${item.unit == 'sac' ? 'sacs' : 'm³'}',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.labelLarge,
                ),
              ),
              _quantityButton(
                icon: Icons.add,
                label: 'Augmenter ${item.name}',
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
                  'Mode de réception',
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
                            'CHANTIER DE DESTINATION',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(color: AppColors.muted),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            'Wilaya 35 - Boumerdès, Commune Zemmouri',
                            style: Theme.of(context).textTheme.titleSmall,
                          ),
                          Text(
                            'Chantier Lot B-14 (Villa individuelle)',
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
                  'Livraison disponible par camion benne 15t',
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
                  title: 'Livraison directe sur chantier',
                  detail: 'Délai estimé : 24 à 48h',
                  price: '${_formatAmount(LivraisonLogic.deliveryPrice)} DA',
                ),
                const SizedBox(height: 8),
                _deliveryOption(
                  method: DeliveryMethod.pickup,
                  title: 'Retrait chez le fournisseur',
                  detail: 'Dépôt Zemmouri • Préparation sous 4h',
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
                'Affectation au Hub Projet',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            "Liez cet approvisionnement pour déduire automatiquement le montant du lot d'exécution.",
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
                    'Étape 2 : Gros œuvre',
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
                  'Règlement à la livraison',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: 3),
                Text(
                  'Paiement convenu directement avec le fournisseur sur place (Espèces, Chèque certifié ou Virement bancaire).',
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
            'Synthèse de la commande',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          _summaryRow(
            'Sous-total matériaux (${_logic.itemCount} lignes)',
            '${_formatAmount(_logic.materialsSubtotal)} DA',
          ),
          const SizedBox(height: 8),
          _summaryRow(
            'Frais de logistique & benne',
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
                  'TOTAL COMMANDE',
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
                        'Impact budget restant',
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
                    'Il reste ${(_logic.remainingBudgetRatio * 100).round()}% du budget alloué à l’étape Gros œuvre.',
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
                'Votre panier est vide',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 6),
              Text(
                'Sélectionnez les agrégats, liants et aciers nécessaires au coulage du plancher.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium
                    ?.copyWith(color: AppColors.muted),
              ),
              const SizedBox(height: 18),
              OutlinedButton.icon(
                onPressed:
                    widget.onBrowseMaterials ??
                    () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Parcourez le marché pour ajouter des matériaux.',
                          ),
                        ),
                      );
                    },
                icon: const Icon(Icons.storefront),
                label: const Text('Parcourir les matériaux'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBottomNavigation() {
    return SafeArea(
      top: false,
      child: Container(
        height: 64,
        decoration: BoxDecoration(
          color: AppColors.surface.withValues(alpha: 0.96),
          boxShadow: [
            BoxShadow(
              color: AppColors.mineral.withValues(alpha: 0.08),
              blurRadius: 12,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _navigationItem(Icons.architecture, 'Projet'),
            _navigationItem(Icons.storefront, 'Marché', active: true),
            _navigationItem(Icons.star_outline, 'Premium'),
            _navigationItem(Icons.person_outline, 'Profil'),
          ],
        ),
      ),
    );
  }

  Widget _navigationItem(IconData icon, String label, {bool active = false}) {
    final color = active ? AppColors.casbah : AppColors.muted;
    return SizedBox(
      width: 72,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 22, color: color),
          const SizedBox(height: 2),
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: color,
              fontWeight: active ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              color: active ? AppColors.terracotta : Colors.transparent,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showConfirmation() async {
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
                'Commande envoyée avec succès !',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 10),
              _pill(
                '${_logic.orderNumber} • Transmise à Matériaux Mitidja',
                background: AppColors.surfaceLow,
                foreground: AppColors.casbah,
                icon: Icons.receipt_long,
              ),
              const SizedBox(height: 12),
              Text(
                'Le bon de préparation a été notifié au dépôt. Le responsable logistique vous appellera pour confirmer l’accès camion.',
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
                      'Date estimée de livraison',
                      _logic.deliveryMethod == DeliveryMethod.direct
                          ? 'Demain, 08:30 - 11:30'
                          : 'Retrait sous 4h',
                    ),
                    const SizedBox(height: 10),
                    _summaryRow('Lieu', 'Zemmouri Lot B-14'),
                    const SizedBox(height: 10),
                    _summaryRow(
                      'Total à régler sur place',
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
                  label: const Text('Voir dans le Suivi du projet'),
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
                  child: const Text('Continuer mes achats'),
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
