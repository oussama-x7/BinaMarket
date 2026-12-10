import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';
import 'package:binamarket/l10n/app_localizations.dart';

class CalculatorParamsCard extends StatelessWidget {
  final TextEditingController areaController;
  final String levelLabel;
  final bool canDecrementLevel;
  final bool canIncrementLevel;
  final VoidCallback onDecrementLevel;
  final VoidCallback onIncrementLevel;
  final int lossPercentage;
  final bool canDecrementLoss;
  final bool canIncrementLoss;
  final VoidCallback onDecrementLoss;
  final VoidCallback onIncrementLoss;
  final bool isCalculating;
  final VoidCallback onCalculate;
  final VoidCallback? onInfoTap;

  const CalculatorParamsCard({
    super.key,
    required this.areaController,
    required this.levelLabel,
    required this.canDecrementLevel,
    required this.canIncrementLevel,
    required this.onDecrementLevel,
    required this.onIncrementLevel,
    required this.lossPercentage,
    required this.canDecrementLoss,
    required this.canIncrementLoss,
    required this.onDecrementLoss,
    required this.onIncrementLoss,
    required this.isCalculating,
    required this.onCalculate,
    this.onInfoTap,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final l10n = AppLocalizations.of(context);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            PositionedDirectional(
              top: -32,
              end: -32,
              child: IgnorePointer(
                child: Opacity(
                  opacity: 0.06,
                  child: CustomPaint(
                    size: const Size(170, 170),
                    painter: const _ZelligeStarPainter(color: AppColors.casbah),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Header row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 28,
                            height: 28,
                            decoration: const BoxDecoration(
                              color: AppColors.surfaceLow,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.tune,
                              size: 16,
                              color: AppColors.primary,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            l10n.calcParamsTitle,
                            style: textTheme.headlineSmall?.copyWith(
                              fontSize: 17,
                              color: AppColors.onSurface,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: onInfoTap,
                        icon: const Icon(
                          Icons.info_outline,
                          size: 20,
                          color: AppColors.muted,
                        ),
                        tooltip: l10n.calcHelpTooltip,
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Input 1: Built Ground Area
                  _buildLabelRow(
                    textTheme,
                    label: l10n.calcBuiltGroundArea,
                    tag: l10n.calcGrossArea,
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 48,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceLow,
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: TextField(
                      controller: areaController,
                      keyboardType: TextInputType.number,
                      style: textTheme.titleMedium?.copyWith(
                        color: AppColors.onSurface,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: InputDecoration(
                        border: InputBorder.none,
                        prefixIcon: const Icon(
                          Icons.square_foot,
                          color: AppColors.outline,
                          size: 20,
                        ),
                        suffixIcon: Padding(
                          padding: const EdgeInsetsDirectional.only(end: 14),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                l10n.unitSqm,
                                style: textTheme.labelMedium?.copyWith(
                                  color: AppColors.muted,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Input 2: Number of Levels
                  _buildLabelRow(
                    textTheme,
                    label: l10n.calcNumLevels,
                    tag: l10n.calcStructureTag,
                    tagColor: const Color(0xFF825422),
                  ),
                  const SizedBox(height: 6),
                  _buildStepper(
                    context,
                    icon: Icons.layers,
                    iconColor: AppColors.primary,
                    valueText: levelLabel,
                    canDecrement: canDecrementLevel,
                    canIncrement: canIncrementLevel,
                    onDecrement: onDecrementLevel,
                    onIncrement: onIncrementLevel,
                  ),
                  const SizedBox(height: 16),

                  // Input 3: Waste & Cutting Margin
                  _buildLabelRow(
                    textTheme,
                    label: l10n.calcWasteMargin,
                    tag: l10n.calcSiteAccuracyTag,
                  ),
                  const SizedBox(height: 6),
                  _buildStepper(
                    context,
                    icon: Icons.pie_chart,
                    iconColor: AppColors.terracotta,
                    valueText: '$lossPercentage%',
                    canDecrement: canDecrementLoss,
                    canIncrement: canIncrementLoss,
                    onDecrement: onDecrementLoss,
                    onIncrement: onIncrementLoss,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(
                        Icons.verified,
                        size: 15,
                        color: Color(0xFF825422),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          l10n.calcRecommendedMargin,
                          style: textTheme.bodySmall?.copyWith(
                            color: AppColors.muted,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Calculate button
                  SizedBox(
                    height: 48,
                    child: FilledButton(
                      onPressed: isCalculating ? null : onCalculate,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.terracotta,
                        foregroundColor: AppColors.white,
                        shape: const StadiumBorder(),
                      ),
                      child: isCalculating
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2.2,
                                color: AppColors.white,
                              ),
                            )
                          : Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Icon(Icons.calculate, size: 20),
                                const SizedBox(width: 8),
                                Text(
                                  l10n.calcCalculateNeeds,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: AppColors.white,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                const Icon(Icons.arrow_forward, size: 18),
                              ],
                            ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLabelRow(
    TextTheme textTheme, {
    required String label,
    required String tag,
    Color tagColor = AppColors.muted,
  }) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(
          child: Text(
            label,
            style: textTheme.labelLarge?.copyWith(
              color: AppColors.onSurface,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        Text(
          tag,
          style: textTheme.labelSmall?.copyWith(
            color: tagColor,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildStepper(
    BuildContext context, {
    required IconData icon,
    required Color iconColor,
    required String valueText,
    required bool canDecrement,
    required bool canIncrement,
    required VoidCallback onDecrement,
    required VoidCallback onIncrement,
  }) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 52,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _StepperButton(
            icon: Icons.remove,
            enabled: canDecrement,
            onTap: onDecrement,
          ),
          Expanded(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 18, color: iconColor),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    valueText,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleMedium?.copyWith(
                      color: AppColors.onSurface,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          _StepperButton(
            icon: Icons.add,
            enabled: canIncrement,
            onTap: onIncrement,
          ),
        ],
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  final IconData icon;
  final bool enabled;
  final VoidCallback onTap;

  const _StepperButton({
    required this.icon,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: enabled ? onTap : null,
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: AppColors.white,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.06),
              blurRadius: 4,
              offset: const Offset(0, 1),
            ),
          ],
        ),
        child: Icon(
          icon,
          size: 18,
          color: enabled ? AppColors.onSurface : AppColors.outline,
        ),
      ),
    );
  }
}

class _ZelligeStarPainter extends CustomPainter {
  final Color color;

  const _ZelligeStarPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final center = Offset(size.width / 2, size.height / 2);
    final outerRadius = size.width / 2;
    final innerRadius = outerRadius * 0.44;
    const points = 8;

    final path = Path();
    for (int i = 0; i < points * 2; i++) {
      final radius = i.isEven ? outerRadius : innerRadius;
      final angle = (i * math.pi / points) - (math.pi / 2);
      final point = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(point.dx, point.dy);
      } else {
        path.lineTo(point.dx, point.dy);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _ZelligeStarPainter oldDelegate) =>
      oldDelegate.color != color;
}
