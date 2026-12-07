import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/core/constants/algeria_wilayas.dart';

class MaterialEstimate {
  final String id;
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final String tagText;
  final String quantityText;
  final String priceRangeText;

  const MaterialEstimate({
    required this.id,
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.tagText,
    required this.quantityText,
    required this.priceRangeText,
  });
}

class CalculatorLogic extends ChangeNotifier {
  static const List<String> _levelLabels = [
    'GF only (1 level)',
    'GF+1 (2 levels)',
    'GF+2 (3 levels)',
    'GF+3 (4 levels)',
  ];
  late final Wilaya wilaya;
  late final String buildingType;
  final TextEditingController areaController = TextEditingController(
    text: '180',
  );

  int _levelIndex = 1; // GF+1 (2 levels)
  int _lossPercentage = 10;
  bool _isCalculating = false;
  bool _isSaved = false;

  late List<MaterialEstimate> _estimates;
  late String _totalRangeText;

  CalculatorLogic() {
    _recompute();
  }

  String get levelLabel => _levelLabels[_levelIndex];
  bool get canDecrementLevel => _levelIndex > 0;
  bool get canIncrementLevel => _levelIndex < _levelLabels.length - 1;

  int get lossPercentage => _lossPercentage;
  bool get canDecrementLoss => _lossPercentage > 4;
  bool get canIncrementLoss => _lossPercentage < 20;

  bool get isCalculating => _isCalculating;
  bool get isSaved => _isSaved;

  List<MaterialEstimate> get estimates => List.unmodifiable(_estimates);
  String get totalRangeText => _totalRangeText;

  void decrementLevel() {
    if (!canDecrementLevel) return;
    _levelIndex--;
    _isSaved = false;
    notifyListeners();
  }

  void incrementLevel() {
    if (!canIncrementLevel) return;
    _levelIndex++;
    _isSaved = false;
    notifyListeners();
  }

  void decrementLoss() {
    if (!canDecrementLoss) return;
    _lossPercentage -= 2;
    _isSaved = false;
    notifyListeners();
  }

  void incrementLoss() {
    if (!canIncrementLoss) return;
    _lossPercentage += 2;
    _isSaved = false;
    notifyListeners();
  }

  Future<void> calculateNeeds() async {
    _isCalculating = true;
    _isSaved = false;
    notifyListeners();

    await Future<void>.delayed(const Duration(milliseconds: 350));

    _recompute();
    _isCalculating = false;
    notifyListeners();
  }

  void saveToProject() {
    _isSaved = true;
    notifyListeners();
  }

  void _recompute() {
    final parsedArea = double.tryParse(areaController.text.trim());
    final area = (parsedArea != null && parsedArea > 0) ? parsedArea : 180.0;
    final levels = _levelIndex + 1;
    final lossFactor = 1 + (_lossPercentage / 100);

    // Baseline is 180 m² × 2 levels × 1.10 = 396
    final scale = (area * levels * lossFactor) / (180.0 * 2.0 * 1.10);

    final cementBags = (420 * scale).round();
    final cementTons = (cementBags * 50 / 1000).round();
    final cementMin = _roundThousand(525000 * scale);
    final cementMax = _roundThousand(580000 * scale);

    final sandM3 = (45 * scale).round();
    final sandTrucks = (sandM3 / 15).ceil();
    final sandMin = _roundThousand(120000 * scale);
    final sandMax = _roundThousand(140000 * scale);

    final gravelM3 = (38 * scale).round();
    final gravelMin = _roundThousand(95000 * scale);
    final gravelMax = _roundThousand(115000 * scale);

    final bricks = ((3800 * scale) / 50).round() * 50;
    final bricksMin = _roundThousand(190000 * scale);
    final bricksMax = _roundThousand(210000 * scale);

    final rebarTons = double.parse((4.8 * scale).toStringAsFixed(1));
    final rebarMin = _roundThousand(480000 * scale);
    final rebarMax = _roundThousand(530000 * scale);

    final totalMin = cementMin + sandMin + gravelMin + bricksMin + rebarMin;
    final totalMax = cementMax + sandMax + gravelMax + bricksMax + rebarMax;
    _totalRangeText = '${_formatInt(totalMin)} – ${_formatInt(totalMax)}';

    _estimates = [
      MaterialEstimate(
        id: 'cement',
        icon: Icons.inventory_2,
        iconColor: const Color(0xFF2C1600),
        iconBgColor: AppColors.ochreFixed,
        title: 'CPJ-CEM II / 42.5 Cement',
        subtitle: 'Packaging: 50 kg bags',
        tagText: '~$cementTons t',
        quantityText: '${_formatInt(cementBags)} bags',
        priceRangeText:
            '${_formatInt(cementMin)} – ${_formatInt(cementMax)} DA',
      ),
      MaterialEstimate(
        id: 'sand',
        icon: Icons.landscape,
        iconColor: AppColors.primary,
        iconBgColor: AppColors.surfaceContainer,
        title: 'Washed Quarry Sand (0/4)',
        subtitle: 'Controlled grain size',
        tagText: '~$sandTrucks trucks 15m³',
        quantityText: '$sandM3 m³',
        priceRangeText: '${_formatInt(sandMin)} – ${_formatInt(sandMax)} DA',
      ),
      MaterialEstimate(
        id: 'gravel',
        icon: Icons.grain,
        iconColor: AppColors.primary,
        iconBgColor: AppColors.surfaceContainer,
        title: 'Crushed Gravel (G1 / G2)',
        subtitle: '15/25 caliber for concrete',
        tagText: 'Aggregates',
        quantityText: '$gravelM3 m³',
        priceRangeText:
            '${_formatInt(gravelMin)} – ${_formatInt(gravelMax)} DA',
      ),
      MaterialEstimate(
        id: 'bricks',
        icon: Icons.domain,
        iconColor: const Color(0xFF360F00),
        iconBgColor: const Color(0xFFFFDBCD),
        title: 'Terracotta Bricks (8 & 12 holes)',
        subtitle: 'Partitions & double walls',
        tagText: 'Std format',
        quantityText: '${_formatInt(bricks)} pcs',
        priceRangeText:
            '${_formatInt(bricksMin)} – ${_formatInt(bricksMax)} DA',
      ),
      MaterialEstimate(
        id: 'rebar',
        icon: Icons.reorder,
        iconColor: AppColors.primary,
        iconBgColor: AppColors.surfaceHigh,
        title: 'High-Bond Steel (FeE500)',
        subtitle: 'Deformed bars Ø10, Ø12, Ø14 mm',
        tagText: 'Reinforcement',
        quantityText: '$rebarTons tonnes',
        priceRangeText: '${_formatInt(rebarMin)} – ${_formatInt(rebarMax)} DA',
      ),
    ];
  }

  int _roundThousand(double value) => ((value / 1000).round()) * 1000;

  String _formatInt(int value) {
    final s = value.toString();
    final buf = StringBuffer();
    for (int i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) {
        buf.write(',');
      }
      buf.write(s[i]);
    }
    return buf.toString();
  }

  @override
  void dispose() {
    areaController.dispose();
    super.dispose();
  }
}
