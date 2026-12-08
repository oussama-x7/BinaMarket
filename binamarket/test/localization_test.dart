import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:binamarket/core/localization/display_labels.dart';
import 'package:binamarket/core/localization/locale_cubit.dart';
import 'package:binamarket/core/locations/commune_model.dart';
import 'package:binamarket/l10n/app_localizations.dart';

void main() {
  group('LocaleCubit', () {
    test('uses supported device locale on first launch and falls back to en', () async {
      SharedPreferences.setMockInitialValues({});
      final frCubit = LocaleCubit();
      await frCubit.init(deviceLocale: const Locale('fr'));
      expect(frCubit.state.languageCode, 'fr');
      await frCubit.close();

      SharedPreferences.setMockInitialValues({});
      final esCubit = LocaleCubit();
      await esCubit.init(deviceLocale: const Locale('es'));
      expect(esCubit.state.languageCode, 'en');
      await esCubit.close();
    });

    test('persists and restores locale from SharedPreferences', () async {
      SharedPreferences.setMockInitialValues({});
      final cubit = LocaleCubit();
      await cubit.init(deviceLocale: const Locale('en'));
      await cubit.setLocale('ar');
      expect(cubit.state.languageCode, 'ar');

      // Unsupported code is ignored
      await cubit.setLocale('de');
      expect(cubit.state.languageCode, 'ar');
      await cubit.close();

      // New instance restores saved 'ar' even if device is 'fr'
      final restored = LocaleCubit();
      await restored.init(deviceLocale: const Locale('fr'));
      expect(restored.state.languageCode, 'ar');
      await restored.close();
    });
  });

  group('ARB parity', () {
    test('every key and placeholder in app_en.arb exists in app_fr.arb and app_ar.arb', () {
      final enMap = jsonDecode(File('lib/l10n/app_en.arb').readAsStringSync())
          as Map<String, dynamic>;
      final frMap = jsonDecode(File('lib/l10n/app_fr.arb').readAsStringSync())
          as Map<String, dynamic>;
      final arMap = jsonDecode(File('lib/l10n/app_ar.arb').readAsStringSync())
          as Map<String, dynamic>;

      final enKeys = enMap.keys.where((k) => !k.startsWith('@')).toList();
      for (final key in enKeys) {
        expect(frMap.containsKey(key), isTrue, reason: 'Missing $key in app_fr.arb');
        expect(arMap.containsKey(key), isTrue, reason: 'Missing $key in app_ar.arb');

        final meta = enMap['@$key'];
        if (meta is Map<String, dynamic> && meta['placeholders'] is Map) {
          final placeholders = (meta['placeholders'] as Map).keys;
          final frValue = frMap[key] as String;
          final arValue = arMap[key] as String;
          for (final ph in placeholders) {
            expect(
              frValue.contains('{$ph}') || frValue.contains('{$ph,'),
              isTrue,
              reason: 'Missing placeholder {$ph} for $key in app_fr.arb',
            );
            expect(
              arValue.contains('{$ph}') || arValue.contains('{$ph,'),
              isTrue,
              reason: 'Missing placeholder {$ph} for $key in app_ar.arb',
            );
          }
        }
      }
    });
  });

  group('DisplayLabels', () {
    testWidgets('translates known values and falls back to raw text for unknown', (tester) async {
      late BuildContext capturedContext;
      await tester.pumpWidget(
        MaterialApp(
          locale: const Locale('ar'),
          supportedLocales: LocaleCubit.supportedLocales,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          home: Builder(
            builder: (context) {
              capturedContext = context;
              return const SizedBox.shrink();
            },
          ),
        ),
      );

      expect(DisplayLabels.phaseName(capturedContext, 'Foundations'), 'الأساسات');
      expect(DisplayLabels.phaseName(capturedContext, 'Custom Phase'), 'Custom Phase');
      expect(DisplayLabels.buildingType(capturedContext, 'house'), 'منزل');
      expect(DisplayLabels.buildingType(capturedContext, 'Warehouse'), 'Warehouse');
      expect(DisplayLabels.orderStatus(capturedContext, 'confirmed'), 'مؤكد');
      expect(DisplayLabels.orderStatus(capturedContext, 'mystery'), 'mystery');
      expect(DisplayLabels.notificationType(capturedContext, null), 'عروض الأسعار والطلبات');
      expect(DisplayLabels.notificationType(capturedContext, 'custom_type'), 'custom_type');

      const commune = CommuneModel(
        id: 1,
        wilayaCode: 35,
        name: 'Zemmouri',
        arName: 'زموري',
      );
      expect(DisplayLabels.communeName(capturedContext, commune), 'زموري');
      expect(DisplayLabels.formatCurrency(capturedContext, 24000), '24,000 دج');
    });
  });
}
