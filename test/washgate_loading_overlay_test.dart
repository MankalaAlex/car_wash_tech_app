import 'package:car_wash_technician/app/custome_widgets/washgate_loading_overlay.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lottie/lottie.dart';

/// The WashGate loader must be full-screen, proportional on every phone size,
/// and never show while `visible` is false.
void main() {
  /// Pumps the overlay on a real render surface of [size] logical pixels, so
  /// `MediaQuery.sizeOf(context)` matches the layout.
  Future<void> pumpOverlay(
    WidgetTester tester, {
    required bool visible,
    required Size size,
  }) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        home: WashGateLoadingOverlay(
          visible: visible,
          child: const Scaffold(body: Text('PAGE')),
        ),
      ),
    );
    // Not pumpAndSettle: the loader animation loops forever.
    await tester.pump();
  }

  testWidgets('no loader while not loading', (tester) async {
    await pumpOverlay(tester, visible: false, size: const Size(390, 844));

    expect(find.byType(LottieBuilder), findsNothing);
    expect(find.text('PAGE'), findsOneWidget);
  });

  testWidgets('loader is drawn in the centre of the screen', (tester) async {
    const size = Size(390, 844);
    await pumpOverlay(tester, visible: true, size: size);

    final center = tester.getCenter(find.byType(LottieBuilder));
    expect(center.dx, moreOrLessEquals(size.width / 2, epsilon: 1));
    expect(center.dy, moreOrLessEquals(size.height / 2, epsilon: 1));
  });

  testWidgets('loader keeps the same relative size on every screen',
      (tester) async {
    for (final size in const [
      Size(320, 568), // small phone
      Size(390, 844), // regular phone
      Size(430, 932), // large phone
      Size(800, 1280), // tablet
    ]) {
      await pumpOverlay(tester, visible: true, size: size);

      final loader = tester.getSize(find.byType(LottieBuilder));
      final expected = size.shortestSide * 0.32;

      expect(
        loader.width,
        moreOrLessEquals(expected, epsilon: 1),
        reason: 'loader width should scale with the screen ($size)',
      );
      expect(
        loader.height,
        moreOrLessEquals(loader.width, epsilon: 1),
        reason: 'the animation is square on every screen ($size)',
      );
    }
  });
}
