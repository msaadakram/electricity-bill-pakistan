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

  // Screens whose original defaults are empty fields need values entered
  // before their result dialog can appear (field order = layout order).
  // At short heights fields may be below the fold, so scroll each field
  // into the hittable area before typing.
  Future<void> enterField(WidgetTester tester, int index, String value) async {
    final finder = find.byType(TextField).at(index);
    for (var drags = 0; drags < 14; drags++) {
      if (finder.evaluate().isNotEmpty) {
        final center = tester.getCenter(finder);
        final viewportHeight =
            tester.view.physicalSize.height / tester.view.devicePixelRatio;
        if (center.dy > 0 && center.dy < viewportHeight - 90) {
          break;
        }
      }
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -180));
      await tester.pump(const Duration(milliseconds: 80));
    }
    await tester.enterText(finder, value);
  }

  Future<void> fillRequiredFields(WidgetTester tester, String key) async {
    switch (key) {
      case 'battery':
        await enterField(tester, 1, '500');
        await enterField(tester, 2, '100');
        await enterField(tester, 3, '12');
      case 'solar plant':
        await enterField(tester, 0, '1000');
        await enterField(tester, 1, '12');
        await enterField(tester, 2, '100');
        await enterField(tester, 3, '5');
        await enterField(tester, 4, '375');
        await enterField(tester, 5, '500');
      case 'ac':
        await enterField(tester, 0, '12');
        await enterField(tester, 1, '10');
      case 'pump':
        await enterField(tester, 0, '100');
        await enterField(tester, 1, '50');
    }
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
        await fillRequiredFields(tester, entry.key);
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

  for (final entry in cases.entries) {
    testWidgets('${entry.key} dialog fits 400x300 at 200%', (tester) async {
      // Fill fields at a tall viewport first (fields stay built), then
      // shrink to the short landscape size before opening the dialog.
      await pumpSmall(tester, entry.value.$1, textScale: 2.0);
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
      await fillRequiredFields(tester, entry.key);
      tester.view.physicalSize = const Size(1200, 900);
      tester.view.devicePixelRatio = 3;
      await tester.pumpAndSettle();
      await tester.tap(find.text(entry.value.$2));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: entry.key);
      expect(find.byType(AlertDialog), findsOneWidget);
    });
  }
}
