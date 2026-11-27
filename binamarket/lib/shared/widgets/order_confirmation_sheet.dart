import 'dart:math' as math;
import 'dart:ui' show ImageFilter;

import 'package:flutter/material.dart';

import '../core/app_theme.dart';

/// Tailwind's default easing: `cubic-bezier(0.4, 0, 0.2, 1)`.
const Curve _tailwindEase = Cubic(0.4, 0, 0.2, 1);

/// Everything the confirmation sheet displays (no page data is hard-coded).
class OrderConfirmationData {
  const OrderConfirmationData({
    required this.reference,
    required this.supplierName,
    required this.deliveryEstimate,
    required this.location,
    required this.totalText,
    this.onViewTracking,
    this.onContinueShopping,
  });

  /// e.g. `#BM-8942`
  final String reference;
  final String supplierName;
  final String deliveryEstimate;
  final String location;

  /// Already formatted, e.g. `675 000 DA`
  final String totalText;

  /// Called after the sheet is closed.
  final VoidCallback? onViewTracking;
  final VoidCallback? onContinueShopping;
}

/// Opens the "Commande envoyée avec succès !" bottom sheet: blurred scrim +
/// sheet sliding up over 300ms. Tapping the scrim or either button closes it.
Future<void> showOrderConfirmationSheet(
  BuildContext context,
  OrderConfirmationData data,
) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: false,
    barrierLabel: 'Fermer',
    barrierColor: Colors.transparent,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (context, animation, secondaryAnimation) =>
        _ConfirmationOverlay(animation: animation, data: data),
  );
}

class _ConfirmationOverlay extends StatelessWidget {
  const _ConfirmationOverlay({required this.animation, required this.data});

  final Animation<double> animation;
  final OrderConfirmationData data;

  @override
  Widget build(BuildContext context) {
    final curved = CurvedAnimation(parent: animation, curve: _tailwindEase);
    final slide = Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
        .animate(curved);
    final screenHeight = MediaQuery.sizeOf(context).height;

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          // Scrim: bg-inverse-surface/40 + backdrop-blur-xs (4px).
          Positioned.fill(
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () => Navigator.of(context).pop(),
              child: AnimatedBuilder(
                animation: curved,
                builder: (context, _) {
                  final t = curved.value;
                  return BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 2 * t, sigmaY: 2 * t),
                    child: ColoredBox(
                      color: Color.lerp(
                          Colors.transparent, AppColors.inverseSurface40, t)!,
                    ),
                  );
                },
              ),
            ),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SlideTransition(
              position: slide,
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 640,
                  maxHeight: math.min(751, screenHeight),
                ),
                child: _SheetContent(data: data),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetContent extends StatelessWidget {
  const _SheetContent({required this.data});

  final OrderConfirmationData data;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppRadius.lg),
        ),
      ),
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(24, 24, 24, 24 + bottomInset),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 48,
                height: 6,
                decoration: BoxDecoration(
                  color: AppColors.surfaceContainerHigh,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
              ),
            ),
            const SizedBox(height: 16),
            _SuccessHeader(data: data),
            const SizedBox(height: 16),
            _OrderDetails(data: data),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Navigator.of(context).pop();
                      data.onViewTracking?.call();
                    },
                    child: Container(
                      height: 48,
                      decoration: BoxDecoration(
                        color: AppColors.primaryContainer,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                        boxShadow: AppShadows.sm,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.architecture,
                              size: 20, color: AppColors.onPrimary),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Text(
                              'Voir dans le Suivi du projet',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.labelLg
                                  .copyWith(color: AppColors.onPrimary),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () {
                      Navigator.of(context).pop();
                      data.onContinueShopping?.call();
                    },
                    child: Container(
                      height: 48,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.surfaceContainerLowest,
                        borderRadius: BorderRadius.circular(AppRadius.full),
                      ),
                      child: Text('Continuer mes achats',
                          style: AppText.labelLg
                              .copyWith(color: AppColors.primary)),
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
}

class _SuccessHeader extends StatelessWidget {
  const _SuccessHeader({required this.data});

  final OrderConfirmationData data;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: const ExcludeSemantics(
              child: SizedBox(
                width: 56,
                height: 56,
                child: CustomPaint(painter: _OrderSentIllustrationPainter()),
              ),
            ),
          ),
          const SizedBox(height: 8), // gap-xs (4) + mb-1 (4)
          Text(
            'Commande envoyée avec succès !',
            textAlign: TextAlign.center,
            style: AppText.headlineLg.copyWith(color: AppColors.onSurface),
          ),
          const SizedBox(height: 4),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.surfaceContainerLow,
              borderRadius: BorderRadius.circular(AppRadius.full),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.receipt_long_outlined,
                    size: 16, color: AppColors.primary),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    '${data.reference} • Transmise à ${data.supplierName}',
                    style: AppText.labelMd.copyWith(color: AppColors.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8), // gap-xs (4) + mt-1 (4)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 310),
            child: Text(
              "Le bon de préparation a été notifié au dépôt. Le responsable "
              "logistique vous appellera pour confirmer l'accès camion.",
              textAlign: TextAlign.center,
              style: AppText.bodyMd.copyWith(color: AppColors.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}

class _OrderDetails extends StatelessWidget {
  const _OrderDetails({required this.data});

  final OrderConfirmationData data;

  @override
  Widget build(BuildContext context) {
    final label = AppText.labelMd.copyWith(color: AppColors.onSurfaceVariant);
    final value = AppText.labelMd.copyWith(color: AppColors.onSurface);

    Widget row(String l, String v, {TextStyle? valueStyle}) => Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: Text(l, style: label)),
            const SizedBox(width: 8),
            Text(v, style: valueStyle ?? value),
          ],
        );

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: AppColors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Column(
        children: [
          row('Date estimée de livraison', data.deliveryEstimate,
              valueStyle: AppText.weight(AppText.labelMd, 600)
                  .copyWith(color: AppColors.secondary)),
          const SizedBox(height: 8),
          row('Lieu', data.location),
          const SizedBox(height: 8),
          row('Total à régler sur place', data.totalText,
              valueStyle: AppText.weight(AppText.labelMd, 700)
                  .copyWith(color: AppColors.primary)),
        ],
      ),
    );
  }
}

/// 56x56 SVG: small building with flags.
class _OrderSentIllustrationPainter extends CustomPainter {
  const _OrderSentIllustrationPainter();

  static const _blue = Color(0xFF1F5FA8);
  static const _sand = Color(0xFFD9A066);
  static const _terracotta = Color(0xFFC8602F);

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 56, size.height / 56);

    Paint fill(Color c) => Paint()..color = c;

    canvas.drawRect(const Rect.fromLTRB(8, 44, 48, 48), fill(_sand));
    canvas.drawRect(
        const Rect.fromLTRB(14, 26, 28, 44), fill(_blue.withAlpha(38))); // .15
    canvas.drawRect(
        const Rect.fromLTRB(28, 18, 42, 44), fill(_blue.withAlpha(64))); // .25
    canvas.drawRect(const Rect.fromLTRB(18, 32, 24, 38), fill(Colors.white));
    canvas.drawRect(const Rect.fromLTRB(32, 24, 38, 30), fill(Colors.white));

    canvas.drawPath(
      Path()
        ..moveTo(28, 12)
        ..lineTo(42, 18)
        ..lineTo(28, 18)
        ..close(),
      fill(_terracotta),
    );
    canvas.drawPath(
      Path()
        ..moveTo(14, 20)
        ..lineTo(28, 26)
        ..lineTo(14, 26)
        ..close(),
      fill(_sand),
    );
    canvas.drawCircle(const Offset(28, 10), 3, fill(_terracotta));
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
