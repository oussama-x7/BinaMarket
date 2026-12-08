import 'package:flutter/material.dart';

import 'package:binamarket/core/theme/colors.dart';

class CalculatorTotalCard extends StatelessWidget {
  final String totalRangeText;
  final bool isSaved;
  final VoidCallback? onSaveToProject;
  final VoidCallback onViewAllOffers;

  const CalculatorTotalCard({
    super.key,
    required this.totalRangeText,
    required this.isSaved,
    required this.onSaveToProject,
    required this.onViewAllOffers,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Grand Total Highlight Box
        Container(
          decoration: BoxDecoration(
            color: AppColors.surfaceContainer,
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
                Positioned(
                  right: 0,
                  top: 0,
                  bottom: 0,
                  width: 112,
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _CasbahArchPainter(
                        color: AppColors.surfaceHigh.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              'ESTIMATED MATERIALS BUDGET',
                              style: textTheme.labelSmall?.copyWith(
                                color: AppColors.muted,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: AppColors.ochreFixed,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: Text(
                              'Algerian Dinar',
                              style: textTheme.labelSmall?.copyWith(
                                color: const Color(0xFF2C1600),
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,

                        children: [
                          Flexible(
                            child: Text(
                              totalRangeText,
                              style: textTheme.headlineMedium?.copyWith(
                                color: AppColors.primary,
                                fontWeight: FontWeight.w700,
                                fontSize: 23,
                              ),
                            ),
                          ),
                          Text(
                            'DA',
                            style: textTheme.titleMedium?.copyWith(
                              color: AppColors.onSurface,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: 0.72,
                          minHeight: 6,
                          backgroundColor: AppColors.surfaceHigh,
                          valueColor: const AlwaysStoppedAnimation<Color>(
                            AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Represents ~42% of estimated structural work cost for this building size.',
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Disclaimer Notice
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                padding: EdgeInsets.only(top: 2),
                child: Icon(Icons.balance, size: 18, color: AppColors.outline),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Indicative estimate based on average DZD market rates. It does not replace a formal assessment by a civil engineer or an approved engineering office (DPA).',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.muted,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Bottom Action Buttons
        SizedBox(
          height: 48,
          child: ElevatedButton.icon(
            onPressed: onSaveToProject,
            icon: Icon(
              isSaved ? Icons.check_circle : Icons.bookmark_add,
              size: 20,
            ),
            label: Text(
              isSaved ? 'Estimate Saved!' : 'Save to Project',
              style: textTheme.labelLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: isSaved
                  ? AppColors.surfaceHigh
                  : AppColors.white,
              foregroundColor: AppColors.primary,
              elevation: isSaved ? 0 : 1,
              shadowColor: Colors.black.withValues(alpha: 0.08),
              shape: const StadiumBorder(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 48,
          child: FilledButton(
            onPressed: onViewAllOffers,
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.surfaceLow,
              foregroundColor: AppColors.casbah,
              elevation: 0,
              shape: const StadiumBorder(),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  'View Offers',
                  style: textTheme.labelLarge?.copyWith(
                    color: AppColors.casbah,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(width: 6),
                const Icon(Icons.trending_flat, size: 18),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _CasbahArchPainter extends CustomPainter {
  final Color color;

  const _CasbahArchPainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(0, size.height)
      ..lineTo(size.width, size.height)
      ..lineTo(size.width, 0)
      ..cubicTo(
        size.width * 0.6,
        0,
        size.width * 0.2,
        size.height * 0.35,
        0,
        size.height,
      )
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _CasbahArchPainter oldDelegate) =>
      oldDelegate.color != color;
}
