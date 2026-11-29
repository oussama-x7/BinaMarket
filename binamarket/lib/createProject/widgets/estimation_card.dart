import 'package:flutter/material.dart';

import '../../app_colors.dart';
import 'budget_distribution.dart';

class EstimationCard extends StatelessWidget {
  const EstimationCard({
    super.key,
    required this.title,
    required this.percent,
    required this.progress,
    required this.description,
    required this.progressColor,
    required this.distribution,
    this.budgetSummary,
    this.budgetPerSquareMeterSummary,
  });

  final String title;
  final int percent;
  final double progress;
  final String description;
  final Color progressColor;
  final List<BudgetDistributionItem> distribution;
  final String? budgetSummary;
  final String? budgetPerSquareMeterSummary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(19),
    decoration: BoxDecoration(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(22),
      boxShadow: const <BoxShadow>[
        BoxShadow(
          color: AppColors.shadow,
          blurRadius: 24,
          offset: Offset(0, 9),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: Text(
                  title,
                  key: ValueKey<String>(title),
                  style: const TextStyle(
                    color: AppColors.textPrimary,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    height: 1.3,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            _PercentBadge(percent: percent, color: progressColor),
          ],
        ),
        const SizedBox(height: 13),
        Container(
          decoration: BoxDecoration(
            color: AppColors.background.withValues(alpha: 0.78),
            borderRadius: BorderRadius.circular(16),
          ),
          clipBehavior: Clip.antiAlias,
          child: const SizedBox(
            height: 146,
            width: double.infinity,
            child: CustomPaint(painter: _ConstructionIllustrationPainter()),
          ),
        ),
        const SizedBox(height: 15),
        TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: progress),
          duration: const Duration(milliseconds: 330),
          curve: Curves.easeOutCubic,
          builder: (BuildContext context, double value, Widget? child) =>
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: value,
                  minHeight: 7,
                  backgroundColor: AppColors.beige,
                  color: progressColor,
                ),
              ),
        ),
        const SizedBox(height: 11),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          child: Text(
            description,
            key: ValueKey<String>(description),
            style: const TextStyle(
              color: AppColors.textSecondary,
              fontSize: 11,
              height: 1.45,
            ),
          ),
        ),
        if (budgetSummary != null) ...[
          const SizedBox(height: 14),
          _EstimateSummary(
            budgetSummary: budgetSummary!,
            budgetPerSquareMeterSummary: budgetPerSquareMeterSummary ?? '',
          ),
        ],
        const SizedBox(height: 17),
        BudgetDistribution(items: distribution),
        const SizedBox(height: 12),
        const _InlineStatusMessage(
          message: 'Répartition illustrative uniquement. Aucun prix réel de matériaux ou de fournisseur n’est utilisé.',
          color: AppColors.textSecondary,
        ),
      ],
    ),
  );
}

class _PercentBadge extends StatelessWidget {
  const _PercentBadge({required this.percent, required this.color});

  final int percent;
  final Color color;

  @override
  Widget build(BuildContext context) => AnimatedContainer(
    duration: const Duration(milliseconds: 220),
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      borderRadius: BorderRadius.circular(20),
    ),
    child: AnimatedSwitcher(
      duration: const Duration(milliseconds: 160),
      child: Text(
        '$percent %',
        key: ValueKey<int>(percent),
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w800,
        ),
      ),
    ),
  );
}

class _EstimateSummary extends StatelessWidget {
  const _EstimateSummary({
    required this.budgetSummary,
    required this.budgetPerSquareMeterSummary,
  });

  final String budgetSummary;
  final String budgetPerSquareMeterSummary;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    decoration: BoxDecoration(
      color: AppColors.success.withValues(alpha: 0.07),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        const Icon(
          Icons.summarize_outlined,
          color: AppColors.success,
          size: 19,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Budget saisi',
                style: TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 10,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                budgetSummary,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 14,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            const Text(
              'Budget / m²',
              style: TextStyle(color: AppColors.textSecondary, fontSize: 9),
            ),
            const SizedBox(height: 2),
            Text(
              budgetPerSquareMeterSummary,
              style: const TextStyle(
                color: AppColors.textPrimary,
                fontSize: 11,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

class _InlineStatusMessage extends StatelessWidget {
  const _InlineStatusMessage({required this.message, required this.color});

  final String message;
  final Color color;

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(Icons.info_outline_rounded, size: 16, color: color),
      const SizedBox(width: 7),
      Expanded(
        child: Text(
          message,
          style: TextStyle(color: color, fontSize: 10, height: 1.4),
        ),
      ),
    ],
  );
}

class _ConstructionIllustrationPainter extends CustomPainter {
  const _ConstructionIllustrationPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final double scaleX = size.width / 360;
    final double scaleY = size.height / 146;
    canvas.save();
    canvas.scale(scaleX, scaleY);

    final Paint groundPaint = Paint()
      ..color = AppColors.beige
      ..strokeWidth = 2;
    canvas.drawLine(const Offset(36, 126), const Offset(326, 126), groundPaint);

    final Path house = Path()
      ..moveTo(96, 60)
      ..lineTo(166, 18)
      ..lineTo(236, 60)
      ..close();
    canvas.drawPath(house, Paint()..color = AppColors.primary);

    final Rect wallRect = const Rect.fromLTRB(108, 58, 224, 126);
    canvas.drawRRect(
      RRect.fromRectAndRadius(wallRect, const Radius.circular(2)),
      Paint()..color = AppColors.surface,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(wallRect, const Radius.circular(2)),
      Paint()
        ..color = AppColors.navyLight
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );

    final Paint windowPaint = Paint()..color = AppColors.navyLight;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(124, 74, 25, 22),
        const Radius.circular(3),
      ),
      windowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(183, 74, 25, 22),
        const Radius.circular(3),
      ),
      windowPaint,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(154, 91, 25, 35),
        const Radius.circular(4),
      ),
      Paint()..color = AppColors.primaryLight,
    );

    final Paint cranePaint = Paint()
      ..color = AppColors.navy
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(276, 40), const Offset(276, 125), cranePaint);
    canvas.drawLine(const Offset(251, 42), const Offset(315, 42), cranePaint);
    canvas.drawLine(const Offset(300, 42), const Offset(300, 70), cranePaint);
    canvas.drawLine(const Offset(268, 50), const Offset(284, 50), cranePaint);
    canvas.drawCircle(
      const Offset(300, 75),
      4,
      Paint()..color = AppColors.gold,
    );
    canvas.drawCircle(
      const Offset(72, 103),
      4,
      Paint()..color = AppColors.gold,
    );
    canvas.drawCircle(
      const Offset(87, 94),
      2.5,
      Paint()..color = AppColors.primaryLight,
    );

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _ConstructionIllustrationPainter oldDelegate) =>
      false;
}
