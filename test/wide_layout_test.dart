import 'package:billchecker/screens/home_screen.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:billchecker/widgets/home_how_it_works.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('home lays out the wide bill preview without overflow', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AppMotion.ambientOverride = false;
    AppMotion.launchOverride = false;
    addTearDown(() {
      AppMotion.ambientOverride = null;
      AppMotion.launchOverride = null;
    });
    tester.view.physicalSize = const Size(2000, 4000);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(theme: AppTheme.light, home: const HomeScreen()),
    );
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.byType(HomeHowItWorks),
      700,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('YOUR BILL AT A GLANCE'), findsOneWidget);
    expect(find.text('Three steps. One bill.'), findsOneWidget);
  });
}
