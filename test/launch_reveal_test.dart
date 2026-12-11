import 'package:billchecker/app.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('launch reveal plays once and settles on the home screen', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AppMotion.launchOverride = true;
    addTearDown(() => AppMotion.launchOverride = null);

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pump();

    expect(find.text('ELECTRICITY BILL PAKISTAN'), findsOneWidget);
    expect(find.text('Electricity Bill Pakistan'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    expect(find.text('ELECTRICITY BILL PAKISTAN'), findsNothing);
    expect(find.text('Electricity Bill Pakistan'), findsOneWidget);
  });

  testWidgets('launch reveal is skipped while automated tests run', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pump();

    expect(find.text('ELECTRICITY BILL PAKISTAN'), findsNothing);
    expect(find.text('Electricity Bill Pakistan'), findsOneWidget);
  });

  testWidgets('home hero is fully opaque after launch without scrolling', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    AppMotion.launchOverride = true;
    addTearDown(() => AppMotion.launchOverride = null);

    await tester.pumpWidget(const BillCheckerApp());
    // Play the reveal to completion without any scroll gesture.
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();

    final heroFades = find.ancestor(
      of: find.text('KNOW YOUR'),
      matching: find.byType(FadeTransition),
    );
    expect(heroFades, findsWidgets);
    for (final element in heroFades.evaluate()) {
      final fade = element.widget as FadeTransition;
      expect(
        fade.opacity.value,
        1.0,
        reason: 'hero fade-in must finish on its own after launch',
      );
    }
    expect(tester.takeException(), isNull);
  });

  testWidgets('launch overlay background is plain white', (tester) async {
    SharedPreferences.setMockInitialValues({});
    AppMotion.launchOverride = true;
    addTearDown(() => AppMotion.launchOverride = null);

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pump();

    final overlay = find.ancestor(
      of: find.text('ELECTRICITY BILL PAKISTAN'),
      matching: find.byType(ColoredBox),
    );
    final coloredBox = tester.widget<ColoredBox>(overlay.first);
    expect(coloredBox.color, Colors.white);
  });
}
