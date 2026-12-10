import 'package:equatable/equatable.dart';

class ComputedMaterial extends Equatable {
  final String id;
  final String materialName;
  final String subtitle;
  final double primaryQuantity;
  final String unit;
  final String tagText;
  final String quantityText;
  final int minPriceDa;
  final int maxPriceDa;

  const ComputedMaterial({
    required this.id,
    required this.materialName,
    required this.subtitle,
    required this.primaryQuantity,
    required this.unit,
    required this.tagText,
    required this.quantityText,
    required this.minPriceDa,
    required this.maxPriceDa,
  });

  String get priceRangeText =>
      '${MaterialCalculator.formatInt(minPriceDa)} – ${MaterialCalculator.formatInt(maxPriceDa)} DA';

  @override
  List<Object?> get props => [
        id,
        materialName,
        primaryQuantity,
        unit,
        tagText,
        quantityText,
        minPriceDa,
        maxPriceDa,
      ];
}

class CalculationResult extends Equatable {
  final double areaM2;
  final int levelIndex;
  final int lossPercent;
  final List<ComputedMaterial> materials;
  final int totalMinDa;
  final int totalMaxDa;

  const CalculationResult({
    required this.areaM2,
    required this.levelIndex,
    required this.lossPercent,
    required this.materials,
    required this.totalMinDa,
    required this.totalMaxDa,
  });

  String get totalRangeText =>
      '${MaterialCalculator.formatInt(totalMinDa)} – ${MaterialCalculator.formatInt(totalMaxDa)}';

  @override
  List<Object?> get props => [
        areaM2,
        levelIndex,
        lossPercent,
        materials,
        totalMinDa,
        totalMaxDa,
      ];
}

abstract final class MaterialCalculator {
  static const List<String> levelLabels = [
    'GF only (1 level)',
    'GF+1 (2 levels)',
    'GF+2 (3 levels)',
    'GF+3 (4 levels)',
  ];

  static CalculationResult calculate({
    required double areaM2,
    required int levelIndex,
    required int lossPercent,
  }) {
    final safeArea = areaM2 > 0 ? areaM2 : 180.0;
    final safeLevelIndex = levelIndex.clamp(0, levelLabels.length - 1);
    final levels = safeLevelIndex + 1;
    final lossFactor = 1 + (lossPercent / 100);

    // Baseline is 180 m² × 2 levels × 1.10 = 396
    final scale = (safeArea * levels * lossFactor) / (180.0 * 2.0 * 1.10);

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

    final materials = [
      ComputedMaterial(
        id: 'cement',
        materialName: 'CPJ-CEM II / 42.5 Cement',
        subtitle: 'Packaging: 50 kg bags',
        primaryQuantity: cementBags.toDouble(),
        unit: 'bags',
        tagText: '~$cementTons t',
        quantityText: '${formatInt(cementBags)} bags',
        minPriceDa: cementMin,
        maxPriceDa: cementMax,
      ),
      ComputedMaterial(
        id: 'sand',
        materialName: 'Washed Quarry Sand (0/4)',
        subtitle: 'Controlled grain size',
        primaryQuantity: sandM3.toDouble(),
        unit: 'm³',
        tagText: '~$sandTrucks trucks 15m³',
        quantityText: '$sandM3 m³',
        minPriceDa: sandMin,
        maxPriceDa: sandMax,
      ),
      ComputedMaterial(
        id: 'gravel',
        materialName: 'Crushed Gravel (G1 / G2)',
        subtitle: '15/25 caliber for concrete',
        primaryQuantity: gravelM3.toDouble(),
        unit: 'm³',
        tagText: 'Aggregates',
        quantityText: '$gravelM3 m³',
        minPriceDa: gravelMin,
        maxPriceDa: gravelMax,
      ),
      ComputedMaterial(
        id: 'bricks',
        materialName: 'Terracotta Bricks (8 & 12 holes)',
        subtitle: 'Partitions & double walls',
        primaryQuantity: bricks.toDouble(),
        unit: 'pcs',
        tagText: 'Std format',
        quantityText: '${formatInt(bricks)} pcs',
        minPriceDa: bricksMin,
        maxPriceDa: bricksMax,
      ),
      ComputedMaterial(
        id: 'rebar',
        materialName: 'High-Bond Steel (FeE500)',
        subtitle: 'Deformed bars Ø10, Ø12, Ø14 mm',
        primaryQuantity: rebarTons,
        unit: 'tonnes',
        tagText: 'Reinforcement',
        quantityText: '$rebarTons tonnes',
        minPriceDa: rebarMin,
        maxPriceDa: rebarMax,
      ),
    ];

    return CalculationResult(
      areaM2: safeArea,
      levelIndex: safeLevelIndex,
      lossPercent: lossPercent,
      materials: materials,
      totalMinDa: totalMin,
      totalMaxDa: totalMax,
    );
  }

  static int _roundThousand(double value) => ((value / 1000).round()) * 1000;

  static String formatInt(int value) {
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
}
