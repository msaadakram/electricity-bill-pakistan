import 'package:billchecker/screens/home_screen.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ambient motion renders the home screen without errors', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    AppMotion.ambientOverride = true;
    addTearDown(() => AppMotion.ambientOverride = null);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: const HomeScreen(),
      ),
    );

    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
    }

    expect(find.text('Electricity Bill Pakistan'), findsWidgets);
    expect(find.text('37 SUPPORTED PROVIDERS'), findsWidgets);

    await tester.drag(find.byType(Scrollable).first, const Offset(0, -700));
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 120));
      expect(tester.takeException(), isNull);
    }

    expect(
      find.text('Select your electricity distribution company'),
      findsOneWidget,
    );
  });
}
