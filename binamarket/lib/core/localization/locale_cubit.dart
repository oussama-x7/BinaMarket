import 'dart:ui' show Locale, PlatformDispatcher;

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binamarket/core/localization/locale_state.dart';

class LocaleCubit extends Cubit<LocaleState> {
  static const String prefKey = 'app_locale';
  static const List<Locale> supportedLocales = [
    Locale('en'),
    Locale('fr'),
    Locale('ar'),
  ];
  static const Set<String> supportedCodes = {'en', 'fr', 'ar'};

  LocaleCubit({Locale? initialLocale})
      : super(LocaleState(locale: initialLocale ?? const Locale('en')));

  Future<void> init({Locale? deviceLocale}) async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getString(prefKey);
    if (saved != null && supportedCodes.contains(saved)) {
      if (!isClosed) emit(LocaleState(locale: Locale(saved)));
      return;
    }
    final resolvedDevice =
        deviceLocale ?? PlatformDispatcher.instance.locale;
    final code = supportedCodes.contains(resolvedDevice.languageCode)
        ? resolvedDevice.languageCode
        : 'en';
    if (!isClosed) emit(LocaleState(locale: Locale(code)));
  }

  Future<void> setLocale(String languageCode) async {
    if (!supportedCodes.contains(languageCode)) return;
    if (state.languageCode == languageCode) return;
    emit(LocaleState(locale: Locale(languageCode)));
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(prefKey, languageCode);
  }
}
