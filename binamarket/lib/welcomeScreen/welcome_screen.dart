import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../reusable/app_colors.dart';
import 'controllers/welcome_controller.dart';
import 'models/onboarding_model.dart';
import 'widgets/welcome_buttons.dart';
import 'widgets/welcome_content.dart';
import 'widgets/welcome_header.dart';
import 'widgets/welcome_illustration.dart';

// Layout breakpoints and limits.
const double _wideBreakpoint = 840;
const double _landscapeBreakpoint = 600;
const double _compactMaxWidth = 560;
const double _wideMaxWidth = 1120;

/// Composes the BinaMarket welcome screen.
///
/// Navigation is intentionally not implemented here: pass [onGetStarted] and
/// [onLogin] when the registration and login screens exist.
///
/// If no [controller] is supplied, the screen creates and disposes its own.
class WelcomeScreen extends StatefulWidget {
  const WelcomeScreen({
    super.key,
    this.controller,
    this.onGetStarted,
    this.onLogin,
  });

  final WelcomeController? controller;
  final VoidCallback? onGetStarted;
  final VoidCallback? onLogin;

  @override
  State<WelcomeScreen> createState() => _WelcomeScreenState();
}

class _WelcomeScreenState extends State<WelcomeScreen>
    with TickerProviderStateMixin {
  late WelcomeController _controller;
  late bool _ownsController;

  /// Plays once: staggered entrance of every section.
  late final AnimationController _entrance;

  /// Loops forever: slow ambient motion (background, illustration).
  late final AnimationController _ambient;

  late final Animation<double> _headerReveal;
  late final Animation<double> _illustrationReveal;
  late final Animation<double> _contentReveal;
  late final Animation<double> _buttonsReveal;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? WelcomeController();

    _entrance = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
    _ambient = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    );

    _headerReveal = _interval(0.0, 0.45);
    _illustrationReveal = _interval(0.1, 0.7);
    _contentReveal = _interval(0.3, 0.85);
    _buttonsReveal = _interval(0.5, 1.0);
  }

  Animation<double> _interval(double begin, double end) {
    return CurvedAnimation(
      parent: _entrance,
      curve: Interval(begin, end, curve: Curves.easeOutCubic),
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Respect the system "reduce motion" / "remove animations" setting.
    if (MediaQuery.disableAnimationsOf(context)) {
      _entrance.value = 1;
      _ambient.stop();
    } else {
      if (_entrance.status == AnimationStatus.dismissed) {
        _entrance.forward();
      }
      if (!_ambient.isAnimating) {
        _ambient.repeat();
      }
    }
  }

  @override
  void didUpdateWidget(covariant WelcomeScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      if (_ownsController) {
        _controller.dispose();
      }
      _ownsController = widget.controller == null;
      _controller = widget.controller ?? WelcomeController();
    }
  }

  @override
  void dispose() {
    _entrance.dispose();
    _ambient.dispose();
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  void _handleGetStarted() => widget.onGetStarted?.call();

  void _handleLogin() => widget.onLogin?.call();

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _controller,
      builder: (context, _) {
        return Directionality(
          textDirection: _controller.textDirection,
          child: Scaffold(
            backgroundColor: AppColors.background,
            body: Stack(
              fit: StackFit.expand,
              children: [
                Positioned.fill(
                  child: _BackgroundDecoration(animation: _ambient),
                ),
                SafeArea(child: _buildResponsiveBody(_controller.content)),
              ],
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Layout
  // ---------------------------------------------------------------------------

  Widget _buildResponsiveBody(OnboardingModel content) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final bool isWide = constraints.maxWidth >= _wideBreakpoint ||
            (constraints.maxWidth >= _landscapeBreakpoint &&
                constraints.maxWidth > constraints.maxHeight);
        final double horizontalPadding =
            isWide ? 48 : (constraints.maxWidth < 380 ? 20 : 28);

        return Center(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              maxWidth: isWide ? _wideMaxWidth : _compactMaxWidth,
            ),
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.only(top: 12, bottom: 4),
                    child: _buildHeader(),
                  ),
                  Expanded(
                    child: isWide
                        ? _buildWideBody(content)
                        : _buildCompactBody(content),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  /// Phones (portrait) and tablets in portrait: a single centred column.
  Widget _buildCompactBody(OnboardingModel content) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double illustrationHeight =
            (constraints.maxHeight * 0.38).clamp(190.0, 420.0).toDouble();

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SizedBox(
                      height: illustrationHeight,
                      child: _buildIllustration(),
                    ),
                    const SizedBox(height: 16),
                    _buildContent(content),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 24, bottom: 20),
                  child: _buildButtons(content),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  /// Tablets and landscape: text + buttons on one side, illustration on the
  /// other. The row order follows the text direction automatically.
  Widget _buildWideBody(OnboardingModel content) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double sceneMaxHeight =
            math.max(constraints.maxHeight - 32, 240.0);

        return SingleChildScrollView(
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: constraints.maxHeight),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      flex: 11,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _buildContent(content),
                          const SizedBox(height: 32),
                          _buildButtons(content),
                        ],
                      ),
                    ),
                    const SizedBox(width: 48),
                    Expanded(
                      flex: 10,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(maxHeight: sceneMaxHeight),
                        child: _buildIllustration(),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Sections (each wrapped with its entrance animation)
  // ---------------------------------------------------------------------------

  Widget _buildHeader() {
    return _Reveal(
      animation: _headerReveal,
      slide: const Offset(0, -0.35),
      child: WelcomeHeader(
        languages: _controller.availableLanguages,
        selectedLanguage: _controller.language,
        onLanguageSelected: _controller.changeLanguage,
      ),
    );
  }

  Widget _buildIllustration() {
    return _Reveal(
      animation: _illustrationReveal,
      scaleBegin: 0.88,
      child: WelcomeIllustration(ambient: _ambient),
    );
  }

  Widget _buildContent(OnboardingModel content) {
    return _Reveal(
      animation: _contentReveal,
      slide: const Offset(0, 0.12),
      child: WelcomeContent(content: content),
    );
  }

  Widget _buildButtons(OnboardingModel content) {
    return _Reveal(
      animation: _buttonsReveal,
      slide: const Offset(0, 0.25),
      child: WelcomeButtons(
        getStartedLabel: content.getStartedLabel,
        loginLabel: content.loginLabel,
        onGetStarted: _handleGetStarted,
        onLogin: _handleLogin,
      ),
    );
  }
}

/// Fade (+ optional slide and scale) driven by an already-curved animation.
class _Reveal extends StatelessWidget {
  const _Reveal({
    required this.animation,
    required this.child,
    this.slide = Offset.zero,
    this.scaleBegin,
  });

  final Animation<double> animation;
  final Widget child;
  final Offset slide;
  final double? scaleBegin;

  @override
  Widget build(BuildContext context) {
    Widget result = child;

    final double? scaleStart = scaleBegin;
    if (scaleStart != null) {
      result = ScaleTransition(
        scale: Tween<double>(begin: scaleStart, end: 1).animate(animation),
        child: result,
      );
    }

    if (slide != Offset.zero) {
      result = SlideTransition(
        position: Tween<Offset>(begin: slide, end: Offset.zero)
            .animate(animation),
        child: result,
      );
    }

    return FadeTransition(opacity: animation, child: result);
  }
}

/// Two softly drifting circles behind the whole screen.
class _BackgroundDecoration extends StatelessWidget {
  const _BackgroundDecoration({required this.animation});

  final Animation<double> animation;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: animation,
          builder: (context, _) {
            final double phase = animation.value * 2 * math.pi;
            return Stack(
              children: [
                PositionedDirectional(
                  top: -130 + math.sin(phase) * 12,
                  end: -120 + math.cos(phase) * 12,
                  child: _circle(360, AppColors.beige.withValues(alpha: 0.8)),
                ),
                PositionedDirectional(
                  bottom: -140 + math.cos(phase) * 12,
                  start: -120 + math.sin(phase) * 12,
                  child: _circle(300, AppColors.gold.withValues(alpha: 0.12)),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  static Widget _circle(double diameter, Color color) {
    return DecoratedBox(
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      child: SizedBox.square(dimension: diameter),
    );
  }
}