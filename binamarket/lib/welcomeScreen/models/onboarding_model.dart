import 'package:flutter/material.dart';

/// Languages supported by the welcome screen.
enum AppLanguage {
  fr(code: 'FR', nativeName: 'Français', textDirection: TextDirection.ltr),
  ar(code: 'AR', nativeName: 'العربية', textDirection: TextDirection.rtl),
  en(code: 'EN', nativeName: 'English', textDirection: TextDirection.ltr);

  const AppLanguage({
    required this.code,
    required this.nativeName,
    required this.textDirection,
  });

  /// Short label shown in the language selector.
  final String code;

  /// Language name written in that language (used for accessibility).
  final String nativeName;

  final TextDirection textDirection;

  bool get isRtl => textDirection == TextDirection.rtl;
}

/// One short selling point shown under the welcome description.
@immutable
class OnboardingHighlight {
  const OnboardingHighlight({required this.icon, required this.label});

  final IconData icon;
  final String label;
}

/// All translated content displayed on the welcome screen.
@immutable
class OnboardingModel {
  const OnboardingModel({
    required this.tagline,
    required this.title,
    required this.titleAccent,
    required this.description,
    required this.highlights,
    required this.getStartedLabel,
    required this.loginLabel,
  });

  /// Small line above the title.
  final String tagline;

  /// Welcome title.
  final String title;

  /// Part of [title] highlighted in the primary colour.
  /// It must be a substring of [title] (otherwise no highlight is applied).
  final String titleAccent;

  /// Welcome description.
  final String description;

  /// Supporting selling points.
  final List<OnboardingHighlight> highlights;

  /// "Get Started" button text.
  final String getStartedLabel;

  /// "Login" button text.
  final String loginLabel;

  /// Returns the content for [language].
  static OnboardingModel forLanguage(AppLanguage language) {
    return switch (language) {
      AppLanguage.fr => _french,
      AppLanguage.ar => _arabic,
      AppLanguage.en => _english,
    };
  }

  static const OnboardingModel _english = OnboardingModel(
    tagline: 'Construction materials marketplace',
    title: 'Everything you need to build, all in one place',
    titleAccent: 'all in one place',
    description:
        'Connect with trusted suppliers across Algeria, compare prices and '
        'order your construction materials with confidence.',
    highlights: [
      OnboardingHighlight(
        icon: Icons.verified_user_rounded,
        label: 'Verified suppliers',
      ),
      OnboardingHighlight(
        icon: Icons.price_check_rounded,
        label: 'Best prices',
      ),
      OnboardingHighlight(
        icon: Icons.local_shipping_rounded,
        label: 'Fast delivery',
      ),
    ],
    getStartedLabel: 'Get Started',
    loginLabel: 'Log In',
  );

  static const OnboardingModel _french = OnboardingModel(
    tagline: 'Marché des matériaux de construction',
    title: "Tout pour construire, au même endroit",
    titleAccent: 'au même endroit',
    description:
        "Connectez-vous à des fournisseurs de confiance partout en Algérie, "
        "comparez les prix et commandez vos matériaux en toute confiance.",
    highlights: [
      OnboardingHighlight(
        icon: Icons.verified_user_rounded,
        label: 'Fournisseurs vérifiés',
      ),
      OnboardingHighlight(
        icon: Icons.price_check_rounded,
        label: 'Meilleurs prix',
      ),
      OnboardingHighlight(
        icon: Icons.local_shipping_rounded,
        label: 'Livraison rapide',
      ),
    ],
    getStartedLabel: 'Commencer',
    loginLabel: 'Se connecter',
  );

  static const OnboardingModel _arabic = OnboardingModel(
    tagline: 'سوق مواد البناء',
    title: 'كل ما تحتاجه للبناء في مكان واحد',
    titleAccent: 'في مكان واحد',
    description:
        'تواصل مع موردين موثوقين في جميع أنحاء الجزائر، وقارن الأسعار، '
        'واطلب مواد البناء بكل ثقة.',
    highlights: [
      OnboardingHighlight(
        icon: Icons.verified_user_rounded,
        label: 'موردون موثوقون',
      ),
      OnboardingHighlight(
        icon: Icons.price_check_rounded,
        label: 'أفضل الأسعار',
      ),
      OnboardingHighlight(
        icon: Icons.local_shipping_rounded,
        label: 'توصيل سريع',
      ),
    ],
    getStartedLabel: 'ابدأ الآن',
    loginLabel: 'تسجيل الدخول',
  );
}