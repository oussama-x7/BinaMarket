import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/features/calculator/presentation/widgets/calculatorParamsCard.dart';
import 'package:binamarket/features/calculator/presentation/widgets/calculatorTotalCard.dart';
import 'package:binamarket/features/calculator/presentation/widgets/materialEstimatedCard.dart';
import 'package:binamarket/features/calculator/logic/calculatorLogic.dart';

class CalculatorScreen extends StatefulWidget {
  final void Function(String? categoryId, String? searchQuery)? onBrowseOffers;

  const CalculatorScreen({super.key, this.onBrowseOffers});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  late final CalculatorLogic _logic;

  @override
  void initState() {
    super.initState();
    _logic = CalculatorLogic();
  }

  @override
  void dispose() {
    _logic.dispose();
    super.dispose();
  }

  void _showSnackBar(String message) {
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

  void _showFormulaInfo() {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('How Quantities Are Estimated'),
        content: const Text(
          'Material quantities are scaled from standard Algerian structural work ratios per built m², multiplied by the number of floors and your chosen waste & cutting margin.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _logic,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Contextual Sub-Header
                  Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.maybePop(context),
                        icon: const Icon(
                          Icons.arrow_back,
                          color: AppColors.onSurface,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Material Calculator',
                              style: textTheme.headlineMedium?.copyWith(
                                fontSize: 20,
                                color: AppColors.onSurface,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Row(
                              children: [
                                Container(
                                  width: 8,
                                  height: 8,
                                  decoration: const BoxDecoration(
                                    color: Color(0xFF825422),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Flexible(
                                  child: Text(
                                    'Villa – Boumerdès (Lot B-14)',
                                    overflow: TextOverflow.ellipsis,
                                    style: textTheme.labelMedium?.copyWith(
                                      color: AppColors.muted,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),

                  // Section 1: Parameters Card
                  CalculatorParamsCard(
                    areaController: _logic.areaController,
                    levelLabel: _logic.levelLabel,
                    canDecrementLevel: _logic.canDecrementLevel,
                    canIncrementLevel: _logic.canIncrementLevel,
                    onDecrementLevel: _logic.decrementLevel,
                    onIncrementLevel: _logic.incrementLevel,
                    lossPercentage: _logic.lossPercentage,
                    canDecrementLoss: _logic.canDecrementLoss,
                    canIncrementLoss: _logic.canIncrementLoss,
                    onDecrementLoss: _logic.decrementLoss,
                    onIncrementLoss: _logic.incrementLoss,
                    isCalculating: _logic.isCalculating,
                    onCalculate: () async {
                      FocusScope.of(context).unfocus();
                      await _logic.calculateNeeds();
                    },
                    onInfoTap: _showFormulaInfo,
                  ),

                  // Section 2: Amazigh Diamond Divider
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 20),
                    child: Row(
                      children: [
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.outline.withValues(alpha: 0.25),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: Opacity(
                            opacity: 0.6,
                            child: CustomPaint(
                              size: const Size(56, 12),
                              painter: const _AmazighDiamondPainter(
                                color: Color(0xFF825422),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: Container(
                            height: 1,
                            color: AppColors.outline.withValues(alpha: 0.25),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Section 3: Estimation Results Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Needs Estimation',
                              style: textTheme.headlineSmall?.copyWith(
                                fontSize: 17,
                                color: AppColors.onSurface,
                              ),
                            ),
                            Text(
                              'Calibrated per built m²',
                              style: textTheme.bodySmall?.copyWith(
                                color: AppColors.muted,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surfaceHigh,
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          'STRUCTURAL & MASONRY',
                          style: textTheme.labelSmall?.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.4,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Material Estimate Cards
                  ..._logic.estimates.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: MaterialEstimateCard(
                        icon: item.icon,
                        iconColor: item.iconColor,
                        iconBgColor: item.iconBgColor,
                        title: item.title,
                        subtitle: item.subtitle,
                        tagText: item.tagText,
                        quantityText: item.quantityText,
                        priceRangeText: item.priceRangeText,
                        onViewOffers: () {
                          if (widget.onBrowseOffers != null) {
                            final (catId, query) = switch (item.id) {
                              'cement' => ('cement', null),
                              'bricks' => ('bricks', null),
                              'rebar' => ('steel', null),
                              'sand' => (null, 'Sand'),
                              'gravel' => (null, 'Gravel'),
                              _ => (null, null),
                            };
                            widget.onBrowseOffers!(catId, query);
                          } else {
                            _showSnackBar(
                              'Viewing marketplace offers for ${item.title}',
                            );
                          }
                        },
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Section 4 & 5: Total Budget & Bottom Actions
                  CalculatorTotalCard(
                    totalRangeText: _logic.totalRangeText,
                    isSaved: _logic.isSaved,
                    onSaveToProject: () {
                      _logic.saveToProject();
                      _showSnackBar('Material estimate saved to project.');
                    },
                    onViewAllOffers: () {
                      if (widget.onBrowseOffers != null) {
                        widget.onBrowseOffers!(null, null);
                      } else {
                        _showSnackBar(
                          'Opening marketplace offers for this estimate',
                        );
                      }
                    },
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _AmazighDiamondPainter extends CustomPainter {
  final Color color;

  const _AmazighDiamondPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    const step = 14.0;
    final midY = size.height / 2;
    for (double x = 0; x + step <= size.width + 0.1; x += step) {
      final path = Path()
        ..moveTo(x, midY)
        ..lineTo(x + step / 2, 1)
        ..lineTo(x + step, midY)
        ..lineTo(x + step / 2, size.height - 1)
        ..close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _AmazighDiamondPainter oldDelegate) =>
      oldDelegate.color != color;
}
