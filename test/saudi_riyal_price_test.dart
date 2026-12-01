import 'package:car_wash_technician/app/custome_widgets/saudi_riyal_price.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('SaudiRiyalPrice renders amount + riyal SVG symbol', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: Center(
            child: SaudiRiyalPrice(
              '150.00',
              style: TextStyle(fontSize: 18, color: Colors.blue),
            ),
          ),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('150.00'), findsOneWidget);
    expect(find.byType(SvgPicture), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
