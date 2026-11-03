import 'package:car_wash_technician/app/localization/localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// Reproduces the crash that happened when the app declared an Arabic locale
/// without providing delegates that support it:
/// "No MaterialLocalizations found. BottomNavigationBar widgets require ..."
void main() {
  const delegates = [
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ];

  Widget buildApp(Locale locale) {
    return GetMaterialApp(
      locale: locale,
      fallbackLocale: Localization.fallbackLocale,
      supportedLocales: Localization.supportedLocales,
      localizationsDelegates: delegates,
      translations: Localization(),
      home: Scaffold(
        body: const Text('body'),
        bottomNavigationBar: BottomNavigationBar(
          currentIndex: 0,
          items: [
            BottomNavigationBarItem(
                icon: const Icon(Icons.home), label: 'home'.tr),
            BottomNavigationBarItem(
              icon: const Icon(Icons.history),
              label: 'history'.tr,
            ),
          ],
        ),
      ),
    );
  }

  testWidgets('Arabic locale provides MaterialLocalizations and RTL direction',
      (tester) async {
    await tester.pumpWidget(buildApp(const Locale('ar', 'SA')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);

    final context = tester.element(find.byType(BottomNavigationBar));
    expect(MaterialLocalizations.of(context), isNotNull);
    expect(Localizations.localeOf(context).languageCode, 'ar');
    expect(Directionality.of(context), TextDirection.rtl);
  });

  testWidgets('English locale keeps LTR direction', (tester) async {
    await tester.pumpWidget(buildApp(const Locale('en', 'US')));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    final context = tester.element(find.byType(BottomNavigationBar));
    expect(Directionality.of(context), TextDirection.ltr);
  });

  test('Translations resolve for the active locale', () {
    expect('home'.tr, isNotEmpty);
  });
}
