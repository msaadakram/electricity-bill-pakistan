import 'package:billchecker/screens/battery_life_screen.dart';
import 'package:billchecker/screens/electricity_bill_screen.dart';
import 'package:billchecker/screens/generator_screen.dart';
import 'package:billchecker/screens/solar_load_screen.dart';
import 'package:billchecker/screens/solar_plant_screen.dart';
import 'package:billchecker/screens/water_pump_screen.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: screen,
      ),
    );
    await tester.pumpAndSettle();
  }

  group('appliance picker', () {
    testWidgets('rejects a fractional number of items', (tester) async {
      await pumpScreen(tester, const ElectricityBillScreen());

      await tester.ensureVisible(find.text('Refrigerator'));
      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(1), '2.5');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('Enter a whole number of items'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
    });

    testWidgets('reopening an appliance keeps the entered decimals', (
      tester,
    ) async {
      await pumpScreen(tester, const ElectricityBillScreen());

      await tester.ensureVisible(find.text('Refrigerator'));
      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextFormField).at(0), '7.5');
      await tester.enterText(find.byType(TextFormField).at(2), '1.25');
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('7.5 W × 1 × 1.25 h/day'), findsOneWidget);

      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();

      final fields = tester
          .widgetList<TextFormField>(find.byType(TextFormField))
          .toList();
      expect(fields[0].controller?.text, '7.5');
      expect(fields[1].controller?.text, '1');
      expect(fields[2].controller?.text, '1.25');
    });

    testWidgets('removes an appliance that was added by mistake', (
      tester,
    ) async {
      await pumpScreen(tester, const ElectricityBillScreen());

      await tester.ensureVisible(find.text('Refrigerator'));
      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.text('350 W × 1 × 1 h/day'), findsOneWidget);

      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Remove'));
      await tester.pumpAndSettle();

      final tile = find
          .ancestor(
            of: find.text('Refrigerator'),
            matching: find.byType(InkWell),
          )
          .first;
      expect(
        find.descendant(
          of: tile,
          matching: find.text('Tap to add wattage, quantity and usage'),
        ),
        findsOneWidget,
      );
      expect(find.text('350 W × 1 × 1 h/day'), findsNothing);
    });
  });

  group('generator calculator', () {
    testWidgets('uses an add action until an appliance is included', (
      tester,
    ) async {
      final semantics = tester.ensureSemantics();

      await pumpScreen(tester, const GeneratorScreen());

      expect(find.bySemanticsLabel('Add Refrigerator'), findsOneWidget);
      expect(find.bySemanticsLabel('Edit Refrigerator'), findsNothing);

      await tester.tap(find.text('Refrigerator'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Save'));
      await tester.pumpAndSettle();

      expect(find.bySemanticsLabel('Edit Refrigerator'), findsOneWidget);
      expect(find.bySemanticsLabel('Add Refrigerator'), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsOneWidget);
      semantics.dispose();
    });
  });

  group('solar load calculator', () {
    testWidgets('rounds the panel count up from the entered load', (
      tester,
    ) async {
      await pumpScreen(tester, const SolarLoadScreen());

      final fanRow = find
          .ancestor(of: find.text('Fans'), matching: find.byType(Row))
          .first;
      await tester.enterText(
        find.descendant(of: fanRow, matching: find.byType(TextField)),
        '10',
      );

      await tester.tap(find.text('Calculate Solar Requirement'));
      await tester.pumpAndSettle();

      expect(find.text('1000 W'), findsOneWidget);
      // 1000 W at 375 W nameplate sized at 80% field yield (300 W) -> 4.
      expect(find.text('4 panels'), findsOneWidget);
    });

    testWidgets('rejects a non-numeric appliance count', (tester) async {
      await pumpScreen(tester, const SolarLoadScreen());

      final fanRow = find
          .ancestor(of: find.text('Fans'), matching: find.byType(Row))
          .first;
      await tester.enterText(
        find.descendant(of: fanRow, matching: find.byType(TextField)),
        'NaN',
      );

      await tester.tap(find.text('Calculate Solar Requirement'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Enter a whole count'), findsOneWidget);
      expect(find.text('Solar load estimate'), findsNothing);
    });

    testWidgets('rejects a count that would be silently clamped', (
      tester,
    ) async {
      await pumpScreen(tester, const SolarLoadScreen());

      final fanRow = find
          .ancestor(of: find.text('Fans'), matching: find.byType(Row))
          .first;
      await tester.enterText(
        find.descendant(of: fanRow, matching: find.byType(TextField)),
        '10001',
      );

      await tester.tap(find.text('Calculate Solar Requirement'));
      await tester.pumpAndSettle();

      expect(find.textContaining('between 0 and 10,000'), findsOneWidget);
      expect(find.text('Solar load estimate'), findsNothing);
    });
  });

  group('battery life calculator', () {
    testWidgets('shows backup time for a single 100Ah 12V battery', (
      tester,
    ) async {
      await pumpScreen(tester, const BatteryLifeScreen());

      // Field order: batteries, load, capacity, voltage (original layout).
      await tester.enterText(find.byType(TextField).at(1), '500');
      await tester.enterText(find.byType(TextField).at(2), '100');
      await tester.enterText(find.byType(TextField).at(3), '12');
      await tester.tap(find.text('Calculate Battery Life'));
      await tester.pumpAndSettle();

      // Original formula: 100 Ah x 12 V / 500 W = 2.4 hours.
      expect(find.text('2.40 hours'), findsOneWidget);
      expect(find.textContaining('100 Ah at 12 V'), findsOneWidget);
    });

    testWidgets('ignores a stale count when switched back to one battery', (
      tester,
    ) async {
      await pumpScreen(tester, const BatteryLifeScreen());

      await tester.tap(find.text('Single Battery'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Series Batteries').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).first, '2.5');

      await tester.tap(find.text('Series Batteries'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Single Battery').last);
      await tester.pumpAndSettle();

      await tester.enterText(find.byType(TextField).at(1), '500');
      await tester.enterText(find.byType(TextField).at(2), '100');
      await tester.enterText(find.byType(TextField).at(3), '12');
      await tester.tap(find.text('Calculate Battery Life'));
      await tester.pumpAndSettle();

      expect(find.text('2.40 hours'), findsOneWidget);
    });

    testWidgets('uses a whole-number keyboard for the battery count', (
      tester,
    ) async {
      await pumpScreen(tester, const BatteryLifeScreen());

      await tester.tap(find.text('Single Battery'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Series Batteries').last);
      await tester.pumpAndSettle();

      final countField = tester.widget<TextField>(find.byType(TextField).first);
      expect(countField.keyboardType, TextInputType.number);
    });

    testWidgets('rejects NaN battery values', (tester) async {
      await pumpScreen(tester, const BatteryLifeScreen());

      await tester.enterText(find.byType(TextField).at(1), 'NaN');

      await tester.tap(find.text('Calculate Battery Life'));
      await tester.pumpAndSettle();

      expect(find.textContaining('Enter valid battery'), findsOneWidget);
      expect(find.text('Battery life estimate'), findsNothing);
    });

    testWidgets('rejects values whose energy would overflow', (tester) async {
      await pumpScreen(tester, const BatteryLifeScreen());

      await tester.enterText(find.byType(TextField).at(1), '500');
      await tester.enterText(find.byType(TextField).at(2), '1e308');
      await tester.enterText(find.byType(TextField).at(3), '12');

      await tester.tap(find.text('Calculate Battery Life'));
      await tester.pumpAndSettle();

      expect(find.textContaining('too large'), findsOneWidget);
      expect(find.text('Battery life estimate'), findsNothing);
    });
  });

  group('solar plant calculator', () {
    // Field order (original layout): total load, battery voltage,
    // battery capacity, required backup time, solar panel watt,
    // connected load to solar panel.
    Future<void> fillSolarPlant(
      WidgetTester tester, {
      String load = '1000',
      String voltage = '12',
      String capacity = '100',
      String backup = '5',
      String panel = '375',
      String connected = '500',
    }) async {
      await tester.enterText(find.byType(TextField).at(0), load);
      await tester.enterText(find.byType(TextField).at(1), voltage);
      await tester.enterText(find.byType(TextField).at(2), capacity);
      await tester.enterText(find.byType(TextField).at(3), backup);
      await tester.enterText(find.byType(TextField).at(4), panel);
      await tester.enterText(find.byType(TextField).at(5), connected);
    }

    testWidgets('sizes the plant with the original six-input model', (
      tester,
    ) async {
      await pumpScreen(tester, const SolarPlantScreen());
      await fillSolarPlant(tester);

      await tester.tap(find.text('Calculate Solar Plant'));
      await tester.pumpAndSettle();

      // Inverter = 1000 x 1.25; single-battery backup = 100x12/1000.
      expect(find.textContaining('1250 watts'), findsOneWidget);
      expect(find.textContaining('1.20 hours'), findsOneWidget);
      // Batteries needed = 5 / 1.2 = 4.17 -> displayed rounded down to 4.
      expect(find.textContaining('4 battery'), findsOneWidget);
      // Solar wattage 12 x 10 x 4.17 = 500 W -> 1.33 -> 1 panel.
      expect(find.textContaining('1 panels'), findsOneWidget);
    });

    testWidgets('rejects a load that overflows the panel calculation', (
      tester,
    ) async {
      await pumpScreen(tester, const SolarPlantScreen());
      await fillSolarPlant(tester, load: '1e308', capacity: '1e308');

      await tester.tap(find.text('Calculate Solar Plant'));
      await tester.pumpAndSettle();

      expect(find.textContaining('too large'), findsOneWidget);
      expect(find.text('Solar plant estimate'), findsNothing);
    });

    testWidgets('rejects a panel rating that overflows the panel count', (
      tester,
    ) async {
      await pumpScreen(tester, const SolarPlantScreen());
      await fillSolarPlant(tester, panel: '1e-320');

      await tester.tap(find.text('Calculate Solar Plant'));
      await tester.pumpAndSettle();

      expect(find.textContaining('too large'), findsOneWidget);
      expect(find.text('Solar plant estimate'), findsNothing);
    });
  });

  group('water pump calculator', () {
    testWidgets('rejects values whose power would overflow', (tester) async {
      await pumpScreen(tester, const WaterPumpScreen());

      await tester.enterText(find.byType(TextField).at(0), '1e308');
      await tester.enterText(find.byType(TextField).at(1), '1e308');

      await tester.tap(find.text('Calculate Pump Power'));
      await tester.pumpAndSettle();

      expect(find.textContaining('too large'), findsOneWidget);
      expect(find.text('Water pump power'), findsNothing);
    });
  });
}
