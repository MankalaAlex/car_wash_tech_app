import 'package:car_wash_technician/app/bindings/splash_screen_bindings.dart';
import 'package:car_wash_technician/app/routes/app_routes.dart';
import 'package:car_wash_technician/app/views/splash_screen_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';

/// The splash screen must NOT use a fixed duration: it stays until the Lottie
/// animation (`assets/animations/washgate-splash.json`, 240 frames @ 60fps =
/// 4s) reaches its last frame, then it navigates.
void main() {
  const secureStorageChannel = MethodChannel(
    'plugins.it_nomads.com/flutter_secure_storage',
  );

  setUp(() {
    // No stored token -> language selection.
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, (call) async {
      if (call.method == 'read') return null;
      if (call.method == 'readAll') return <String, String>{};
      return null;
    });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(secureStorageChannel, null);
  });

  Widget buildApp() => GetMaterialApp(
        initialRoute: Routes.splash,
        getPages: [
          GetPage(
            name: Routes.splash,
            page: () => const SplashScreenView(),
            binding: SplashScreenBindings(),
          ),
          GetPage(
            name: Routes.langeSelection,
            page: () => const Scaffold(body: Text('LANGUAGE_SELECTION')),
          ),
        ],
      );

  testWidgets('navigates only after the splash animation completed', (
    tester,
  ) async {
    // The Lottie asset is read from disk, which needs a real event loop.
    await tester.runAsync(() async {
      await tester.pumpWidget(buildApp());
      await Future.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    // Animation just started: still on splash, no navigation yet.
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('LANGUAGE_SELECTION'), findsNothing);
    expect(Get.currentRoute, Routes.splash);

    // Half way through the 4s animation: still on splash.
    await tester.pump(const Duration(seconds: 2));
    expect(find.text('LANGUAGE_SELECTION'), findsNothing);
    expect(Get.currentRoute, Routes.splash);

    // Past the last frame of the animation: navigation fired.
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();
    expect(Get.currentRoute, Routes.langeSelection);
    expect(find.text('LANGUAGE_SELECTION'), findsOneWidget);
  });
}
