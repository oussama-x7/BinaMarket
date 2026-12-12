import 'package:flutter/material.dart';

import '../../reusable/app_colors.dart';
import '../models/onboarding_model.dart';

/// Eyebrow line, title, description and the supporting highlights.
class WelcomeContent extends StatelessWidget {
  const WelcomeContent({super.key, required this.content});

  final OnboardingModel content;

  @override
  Widget build(BuildContext context) {
    final bool isRtl = Directionality.of(context) == TextDirection.rtl;

    return LayoutBuilder(
      builder: (context, constraints) {
        final double width =
            constraints.maxWidth.isFinite ? constraints.maxWidth : 360;
        final double titleSize = (width * 0.085).clamp(26.0, 40.0).toDouble();
        final double bodySize = (width * 0.04).clamp(15.0, 18.0).toDouble();

        // Swaps instantly when the language changes and fades the new text in.
        return AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          switchInCurve: Curves.easeOut,
          layoutBuilder: (Widget? current, List<Widget> previous) {
            return current ?? const SizedBox.shrink();
          },
          child: _ContentBody(
            key: ValueKey<String>(content.title),
            content: content,
            titleSize: titleSize,
            bodySize: bodySize,
            isRtl: isRtl,
          ),
        );
      },
    );
  }
}

class _ContentBody extends StatelessWidget {
  const _ContentBody({
    super.key,
    required this.content,
    required this.titleSize,
    required this.bodySize,
    required this.isRtl,
  });

  final OnboardingModel content;
  final double titleSize;
  final double bodySize;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    // Arabic needs more line height and must never use letter spacing.
    final TextStyle titleStyle = TextStyle(
      fontSize: titleSize,
      fontWeight: FontWeight.w800,
      height: isRtl ? 1.35 : 1.15,
      letterSpacing: isRtl ? 0 : -0.8,
      color: AppColors.textPrimary,
    );
    final TextStyle bodyStyle = TextStyle(
      fontSize: bodySize,
      height: isRtl ? 1.7 : 1.5,
      color: AppColors.textSecondary,
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _Eyebrow(text: content.tagline, isRtl: isRtl),
        const SizedBox(height: 14),
        Text.rich(
          _buildTitleSpan(),
          style: titleStyle,
          textAlign: TextAlign.start,
        ),
        const SizedBox(height: 14),
        Text(content.description, style: bodyStyle),
        const SizedBox(height: 20),
        Wrap(
          spacing: 20,
          runSpacing: 10,
          children: [
            for (final OnboardingHighlight highlight in content.highlights)
              _HighlightItem(highlight: highlight),
          ],
        ),
      ],
    );
  }

  /// Highlights [OnboardingModel.titleAccent] inside the title.
  TextSpan _buildTitleSpan() {
    final String title = content.title;
    final String accent = content.titleAccent;
    final int start = accent.isEmpty ? -1 : title.indexOf(accent);

    if (start < 0) {
      return TextSpan(text: title);
    }

    final int end = start + accent.length;
    return TextSpan(
      children: [
        TextSpan(text: title.substring(0, start)),
        TextSpan(
          text: title.substring(start, end),
          style: const TextStyle(color: AppColors.primary),
        ),
        TextSpan(text: title.substring(end)),
      ],
    );
  }
}

class _Eyebrow extends StatelessWidget {
  const _Eyebrow({required this.text, required this.isRtl});

  final String text;
  final bool isRtl;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.gold,
            borderRadius: BorderRadius.all(Radius.circular(2)),
          ),
          child: SizedBox(width: 26, height: 4),
        ),
        const SizedBox(width: 10),
        Flexible(
          child: Text(
            isRtl ? text : text.toUpperCase(),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: isRtl ? 0 : 1.4,
              color: AppColors.primaryDark,
            ),
          ),
        ),
      ],
    );
  }
}

class _HighlightItem extends StatelessWidget {
  const _HighlightItem({required this.highlight});

  final OnboardingHighlight highlight;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.gold.withValues(alpha: 0.22),
            shape: BoxShape.circle,
          ),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Icon(
              highlight.icon,
              size: 16,
              color: AppColors.primaryDark,
            ),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(
            highlight.label,
            style: const TextStyle(
              fontSize: 13.5,
              fontWeight: FontWeight.w600,
              color: AppColors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}