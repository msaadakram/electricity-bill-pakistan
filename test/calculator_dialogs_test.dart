import 'package:billchecker/screens/air_conditioner_screen.dart';
import 'package:billchecker/screens/battery_life_screen.dart';
import 'package:billchecker/screens/electricity_bill_screen.dart';
import 'package:billchecker/screens/generator_screen.dart';
import 'package:billchecker/screens/solar_load_screen.dart';
import 'package:billchecker/screens/solar_plant_screen.dart';
import 'package:billchecker/screens/water_pump_screen.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() {
    AppMotion.ambientOverride = false;
    AppMotion.launchOverride = false;
  });
  tearDown(() {
    AppMotion.ambientOverride = null;
    AppMotion.launchOverride = null;
  });

  Future<void> pumpSmall(
    WidgetTester tester,
    Widget screen, {
    double textScale = 1.3,
  }) async {
    tester.view.physicalSize = const Size(960, 6000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  final cases = <String, (Widget, String)>{
    'electricity': (const ElectricityBillScreen(), 'Calculate Result'),
    'generator': (const GeneratorScreen(), 'Calculate Generator Size'),
    'solar plant': (const SolarPlantScreen(), 'Calculate Solar Plant'),
    'solar load': (const SolarLoadScreen(), 'Calculate Solar Requirement'),
    'battery': (const BatteryLifeScreen(), 'Calculate Battery Life'),
    'ac': (const AirConditionerScreen(), 'Calculate AC Size'),
    'pump': (const WaterPumpScreen(), 'Calculate Pump Power'),
  };

  for (final textScale in [1.3, 2.0]) {
    final label = '${(textScale * 100).round()}%';

    for (final entry in cases.entries) {
      testWidgets('${entry.key} dialog fits 320dp at $label', (tester) async {
        await pumpSmall(tester, entry.value.$1, textScale: textScale);
        if (entry.key == 'electricity' || entry.key == 'generator') {
          await tester.ensureVisible(find.text('Refrigerator'));
          await tester.tap(find.text('Refrigerator'));
          await tester.pumpAndSettle();
          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
        }
        await tester.tap(find.text(entry.value.$2));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.byType(AlertDialog), findsOneWidget);
      });
    }

    testWidgets('appliance editor with Remove fits 320dp at $label', (
      tester,
    ) async {
      await pumpSmall(
        tester,
        const ElectricityBillScreen(),
        textScale: textScale,
      );

      await tester.ensureVisible(find.text('Refrigerator'));
      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();

      expect(find.text('Remove'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  // Short landscape phones: dialog content must scroll instead of
  // overflowing (the AC dialog previously overflowed by hundreds of
  // pixels at 400x300dp with 200% text because its content was a bare
  // Column squeezed into the few pixels left beside title/actions).
  Future<void> pumpShort(WidgetTester tester, Widget screen) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(2.0)),
          child: child!,
        ),
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final entry in cases.entries) {
    testWidgets('${entry.key} dialog fits 400x300 at 200%', (tester) async {
      await pumpShort(tester, entry.value.$1);
      if (entry.key == 'electricity' || entry.key == 'generator') {
        await tester.scrollUntilVisible(
          find.text('Refrigerator'),
          200,
          scrollable: find.byType(Scrollable).first,
        );
        // scrollUntilVisible can leave the tile half-hidden under the
        // bottom action bar at short heights; align it fully first.
        await tester.ensureVisible(find.text('Refrigerator'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Refrigerator'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text(entry.value.$2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: entry.key);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  }
}
