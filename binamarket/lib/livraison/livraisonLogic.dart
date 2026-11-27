
import 'package:flutter/foundation.dart';

/// Formats an integer amount with spaces as thousand separators:
/// `1250000` -> `1 250 000`.
String formatAmount(int value) {
  final negative = value < 0;
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    if (i > 0 && (digits.length - i) % 3 == 0) buffer.write(' ');
    buffer.write(digits[i]);
  }
  return '${negative ? '-' : ''}$buffer';
}

/// `1250000` -> `1 250 000 DA`
String formatDA(int value) => '${formatAmount(value)} DA';

// ---------------------------------------------------------------------------
// Models
// ---------------------------------------------------------------------------

class Supplier {
  const Supplier({
    required this.name,
    required this.location,
    this.verified = false,
  });

  final String name;
  final String location;
  final bool verified;
}

class CartLine {
  CartLine({
    required this.name,
    required this.unitPrice,
    required this.unit,
    required this.quantity,
    required this.quantityUnit,
    required this.quantityCaption,
    required this.step,
    this.minQuantity = 1,
  });

  final String name;

  /// Price per [unit], in DA.
  final int unitPrice;

  /// Price unit label shown after the price (`/ sac`, `/ m³`).
  final String unit;

  int quantity;

  /// Quantity unit shown next to the number (`sacs`, `m³`).
  final String quantityUnit;
  final String quantityCaption;

  /// How much one tap on +/- changes the quantity.
  final int step;
  final int minQuantity;

  int get total => unitPrice * quantity;
  String get quantityText => '$quantity $quantityUnit';
  bool get canDecrease => quantity - step >= minQuantity;
}

enum DeliveryMode { onSite, pickup }

class DeliveryOption {
  const DeliveryOption({
    required this.mode,
    required this.title,
    required this.subtitle,
    required this.fee,
  });

  final DeliveryMode mode;
  final String title;
  final String subtitle;

  /// Logistics fee in DA (0 = free).
  final int fee;
}

class ProjectStep {
  const ProjectStep({
    required this.number,
    required this.label,
    required this.allocatedBudget,
    required this.spentBudget,
  });

  final int number;
  final String label;
  final int allocatedBudget;

  /// Amount already spent on this step, before the current cart.
  final int spentBudget;
}

// ---------------------------------------------------------------------------
// Logic
// ---------------------------------------------------------------------------

/// State + business rules of the "Livraison" (cart / delivery) page.
///
/// The UI only listens to this object (`ListenableBuilder`) and calls its
/// methods; nothing here depends on Flutter widgets, so it is easy to test and
/// to plug to your API later (see the `TODO`s).
class LivraisonLogic extends ChangeNotifier {
  LivraisonLogic({
    Supplier? supplier,
    List<CartLine>? lines,
    List<DeliveryOption>? deliveryOptions,
    ProjectStep? projectStep,
    this.siteTitle = 'Wilaya 35 - Boumerdès, Commune Zemmouri',
    this.siteSubtitle = 'Chantier Lot B-14 (Villa individuelle)',
    this.siteShortName = 'Zemmouri Lot B-14',
    this.siteNote = 'Livraison disponible par camion benne 15t',
    this.wilayaLabel = 'Boumerdès',
  })  : supplier = supplier ??
            const Supplier(
              name: 'Matériaux Mitidja & Fils',
              location: 'Dépôt Zemmouri, Boumerdès',
              verified: true,
            ),
        lines = lines ??
            [
              CartLine(
                name: 'Ciment CPJ 42.5 (50 kg)',
                unitPrice: 1250,
                unit: '/ sac',
                quantity: 420,
                quantityUnit: 'sacs',
                quantityCaption: 'Quantité requise',
                step: 10,
              ),
              CartLine(
                name: 'Sable lavé de carrière (0/4)',
                unitPrice: 2800,
                unit: '/ m³',
                quantity: 45,
                quantityUnit: 'm³',
                quantityCaption: 'Volume de chargement',
                step: 5,
              ),
            ],
        deliveryOptions = deliveryOptions ??
            const [
              DeliveryOption(
                mode: DeliveryMode.onSite,
                title: 'Livraison directe sur chantier',
                subtitle: 'Délai estimé : 24 à 48h',
                fee: 24000,
              ),
              DeliveryOption(
                mode: DeliveryMode.pickup,
                title: 'Retrait chez le fournisseur',
                subtitle: 'Dépôt Zemmouri • Préparation sous 4h',
                fee: 0,
              ),
            ],
        projectStep = projectStep ??
            const ProjectStep(
              number: 2,
              label: 'Gros œuvre',
              allocatedBudget: 4840000,
              spentBudget: 2180000,
            );

  // ---- static data (TODO: load from your API / previous screens) ----------
  final Supplier supplier;
  final List<CartLine> lines;
  final List<DeliveryOption> deliveryOptions;
  final ProjectStep projectStep;
  final String siteTitle;
  final String siteSubtitle;
  final String siteShortName;
  final String siteNote;
  final String wilayaLabel;

  // ---- UI state -------------------------------------------------------------
  DeliveryMode _deliveryMode = DeliveryMode.onSite;
  bool _submitting = false;
  String? _orderReference;

  DeliveryMode get deliveryMode => _deliveryMode;
  bool get isSubmitting => _submitting;

  /// Set once [submitOrder] succeeded, e.g. `#BM-8942`.
  String? get orderReference => _orderReference;

  bool get isEmpty => lines.isEmpty;

  // ---- derived values -------------------------------------------------------
  DeliveryOption get selectedDelivery =>
      deliveryOptions.firstWhere((o) => o.mode == _deliveryMode);

  int get materialsSubtotal => lines.fold(0, (sum, l) => sum + l.total);
  int get logisticsFee => selectedDelivery.fee;
  int get total => materialsSubtotal + logisticsFee;

  int get remainingBudget =>
      projectStep.allocatedBudget - projectStep.spentBudget - total;

  /// 0..1 – share of the step budget still available after this order.
  double get remainingBudgetRatio {
    if (projectStep.allocatedBudget <= 0) return 0;
    return (remainingBudget / projectStep.allocatedBudget).clamp(0.0, 1.0);
  }

  int get remainingBudgetPercent => (remainingBudgetRatio * 100).round();
  bool get overBudget => remainingBudget < 0;

  String get deliveryEstimate => _deliveryMode == DeliveryMode.onSite
      ? 'Demain, 08:30 - 11:30'
      : 'Aujourd’hui, après 4h';

  // ---- actions --------------------------------------------------------------
  void increase(CartLine line) {
    line.quantity += line.step;
    notifyListeners();
  }

  void decrease(CartLine line) {
    if (!line.canDecrease) return;
    line.quantity -= line.step;
    notifyListeners();
  }

  void selectDelivery(DeliveryMode mode) {
    if (_deliveryMode == mode) return;
    _deliveryMode = mode;
    notifyListeners();
  }

  /// Sends the order. Returns `true` on success.
  Future<bool> submitOrder() async {
    if (_submitting || isEmpty) return false;
    _submitting = true;
    notifyListeners();
    try {
      // TODO: replace by the real API call (send lines, delivery mode, step).
      await Future<void>.delayed(const Duration(milliseconds: 300));
      _orderReference = '#BM-8942'; // TODO: reference returned by the server
      return true;
    } catch (_) {
      return false;
    } finally {
      _submitting = false;
      notifyListeners();
    }
  }
}
