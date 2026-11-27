import 'package:flutter/material.dart';

import '../core/app_theme.dart';
import 'pressable_scale.dart';

/// Generic "empty" card: illustration, title, message and an action button.
class EmptyStateCard extends StatelessWidget {
  const EmptyStateCard({
    super.key,
    this.title = 'Votre panier est vide',
    this.message = 'Sélectionnez les agrégats, liants et aciers nécessaires '
        'au coulage du plancher.',
    this.actionLabel = 'Parcourir les matériaux',
    this.onAction,
    this.badge,
    this.caption,
  });

  final String title;
  final String message;
  final String actionLabel;
  final VoidCallback? onAction;

  /// Optional small pill on the right of the caption (e.g. "Simulation").
  final String? badge;

  /// Optional small caps caption on top (e.g. "APERÇU ÉTAT VIDE").
  final String? caption;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          if (caption != null || badge != null) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(
                  child: Text(
                    caption ?? '',
                    style: AppText.labelSm.copyWith(
                      color: AppColors.onSurfaceVariant,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                if (badge != null)
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.surfaceContainer,
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(badge!,
                        style: AppText.labelSm
                            .copyWith(color: AppColors.onSurfaceVariant)),
                  ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          Container(
            width: 64,
            height: 64,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const ExcludeSemantics(
              child: SizedBox(
                width: 36,
                height: 36,
                child: CustomPaint(painter: EmptyCartIllustrationPainter()),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(title,
              textAlign: TextAlign.center,
              style: AppText.headlineSm.copyWith(color: AppColors.onSurface)),
          const SizedBox(height: 2),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(
              message,
              textAlign: TextAlign.center,
              style: AppText.bodySm.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ),
          const SizedBox(height: 8),
          PressableScale(
            onTap: onAction,
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: BoxDecoration(
                color: AppColors.surfaceContainerLowest,
                borderRadius: BorderRadius.circular(AppRadius.full),
                boxShadow: AppShadows.sm,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.storefront_outlined,
                      size: 16, color: AppColors.primary),
                  const SizedBox(width: 6),
                  Text(actionLabel,
                      style: AppText.labelMd.copyWith(color: AppColors.primary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// 36x36 SVG: arch, base line and dot.
class EmptyCartIllustrationPainter extends CustomPainter {
  const EmptyCartIllustrationPainter();

  static const _blue = Color(0xFF1F5FA8);
  static const _sand = Color(0xFFD9A066);
  static const _terracotta = Color(0xFFC8602F);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 36, size.height / 36);

    final fill = Path()
      ..moveTo(6, 26)
      ..cubicTo(6, 16.0589, 11.3726, 8, 18, 8)
      ..cubicTo(24.6274, 8, 30, 16.0589, 30, 26)
      ..lineTo(6, 26)
      ..close();
    canvas.drawPath(fill, Paint()..color = _blue.withAlpha(31)); // 0.12

    final arch = Path()
      ..moveTo(10, 26)
      ..cubicTo(10, 18.268, 13.5817, 12, 18, 12)
      ..cubicTo(22.4183, 12, 26, 18.268, 26, 26);
    canvas.drawPath(
      arch,
      Paint()
        ..color = _blue
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawLine(
      const Offset(12, 28),
      const Offset(24, 28),
      Paint()
        ..color = _sand
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round,
    );

    canvas.drawCircle(const Offset(18, 22), 3, Paint()..color = _terracotta);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
