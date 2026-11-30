import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';

/// "Get Started" (primary) and "Login" (secondary) buttons.
///
/// The widget never navigates by itself: it only reports taps through
/// [onGetStarted] and [onLogin].
class WelcomeButtons extends StatelessWidget {
  const WelcomeButtons({
    super.key,
    required this.getStartedLabel,
    required this.loginLabel,
    required this.onGetStarted,
    required this.onLogin,
  });

  final String getStartedLabel;
  final String loginLabel;
  final VoidCallback onGetStarted;
  final VoidCallback onLogin;

  static const double _maxWidth = 460;

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;
    final IconData arrowIcon =
        isRtl ? Icons.arrow_back_rounded : Icons.arrow_forward_rounded;

    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: _maxWidth),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _PressableSurface(
              height: 58,
              color: AppColors.primary,
              splashColor: AppColors.textLight.withValues(alpha: 0.2),
              semanticLabel: getStartedLabel,
              onTap: onGetStarted,
              shadows: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.35),
                  blurRadius: 22,
                  offset: const Offset(0, 10),
                ),
              ],
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Flexible(
                    child: Text(
                      getStartedLabel,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.textLight,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.textLight.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: SizedBox.square(
                      dimension: 30,
                      child: Center(
                        child: Icon(
                          arrowIcon,
                          size: 18,
                          color: AppColors.textLight,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            _PressableSurface(
              height: 54,
              color: AppColors.beige,
              splashColor: AppColors.primary.withValues(alpha: 0.16),
              semanticLabel: loginLabel,
              onTap: onLogin,
              child: Text(
                loginLabel,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Rounded button surface with ripple and a subtle press-scale animation.
class _PressableSurface extends StatefulWidget {
  const _PressableSurface({
    required this.height,
    required this.color,
    required this.splashColor,
    required this.semanticLabel,
    required this.onTap,
    required this.child,
    this.shadows = const <BoxShadow>[],
  });

  final double height;
  final Color color;
  final Color splashColor;
  final String semanticLabel;
  final VoidCallback onTap;
  final Widget child;
  final List<BoxShadow> shadows;

  @override
  State<_PressableSurface> createState() => _PressableSurfaceState();
}

class _PressableSurfaceState extends State<_PressableSurface> {
  static const BorderRadius _radius = BorderRadius.all(Radius.circular(18));

  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: widget.semanticLabel,
      excludeSemantics: true,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: _radius,
            boxShadow: widget.shadows,
          ),
          child: Material(
            color: widget.color,
            borderRadius: _radius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onTap: widget.onTap,
              onHighlightChanged: _setPressed,
              splashColor: widget.splashColor,
              child: SizedBox(
                height: widget.height,
                child: Center(child: widget.child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}