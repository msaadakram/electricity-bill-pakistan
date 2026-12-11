import 'package:billchecker/app.dart';
import 'package:billchecker/screens/calculator_hub_screen.dart';
import 'package:billchecker/screens/home_screen.dart';
import 'package:billchecker/screens/info_screen.dart';
import 'package:billchecker/screens/electricity_bill_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  Future<void> scrollTo(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      260,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('home shows company selection and opens a bill reference form', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pumpAndSettle();

    expect(find.text('Electricity Bill Pakistan'), findsOneWidget);

    await scrollTo(
      tester,
      find.text('Select your electricity distribution company'),
    );

    expect(find.text('IESCO'), findsOneWidget);
    expect(
      find.text('Select your electricity distribution company'),
      findsOneWidget,
    );

    await scrollTo(tester, find.text('IESCO'));
    await tester.tap(find.text('IESCO'));
    await tester.pumpAndSettle();

    expect(find.text('Reference No.'), findsOneWidget);
    expect(find.text('IESCO Bill'), findsOneWidget);
    // The sample number is a hint only — the field itself starts empty so
    // it can never be submitted by accident.
    expect(find.textContaining('13141131538600'), findsOneWidget);
    final referenceField = tester.widget<TextField>(
      find.byKey(const Key('reference-number-field')),
    );
    expect(referenceField.controller?.text, isEmpty);
  });

  testWidgets('home electricity tool opens the bill calculator directly', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('ELECTRICITY BILL'));
    // scrollUntilVisible can stop with the card tucked under the app bar.
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 220));
    await tester.pumpAndSettle();
    await tester.tap(find.text('ELECTRICITY BILL'));
    await tester.pumpAndSettle();

    expect(find.byType(ElectricityBillScreen), findsOneWidget);
    expect(find.byType(CalculatorHubScreen), findsNothing);
  });

  testWidgets('drawer opens the calculator hub', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electricity Calculator'));
    await tester.pumpAndSettle();

    expect(find.text('Calculators'), findsOneWidget);
    expect(find.text('Home Electricity Bill'), findsOneWidget);
    expect(find.text('Solar Plant For Your Home'), findsOneWidget);
  });

  testWidgets('first-run disclaimer then outside-Pakistan dialog', (
    tester,
  ) async {
    HomeScreen.skipFirstRunDialogsForTesting = false;
    addTearDown(() {
      HomeScreen.skipFirstRunDialogsForTesting = true;
    });
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pumpAndSettle();

    // First launch: disclaimer dialog (barrier-dismiss disabled).
    expect(find.textContaining('official provider websites:'), findsOneWidget);
    await tester.tap(find.text('Close'));
    await tester.pumpAndSettle();

    // Then the outside-Pakistan question; YES switches the provider list.
    // Also present as the home toggle label behind the dialog.
    expect(find.text('Are you currently outside Pakistan?'), findsWidgets);
    await tester.tap(find.text('YES'));
    await tester.pumpAndSettle();

    expect(find.text('Pay bills from outside Pakistan'), findsOneWidget);
  });

  testWidgets('privacy page offers the hosted online policy', (tester) async {
    await tester.pumpWidget(MaterialApp(home: InfoScreen.privacy()));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(
      find.text('View online privacy policy'),
      200,
    );
    await tester.pumpAndSettle();
    expect(find.text('View online privacy policy'), findsOneWidget);
    expect(find.text('Your privacy'), findsOneWidget);
  });

  testWidgets('outside Pakistan switch shows the overseas bill companies', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pumpAndSettle();

    await scrollTo(tester, find.text('Are you currently outside Pakistan?'));
    await tester.tap(find.text('Are you currently outside Pakistan?'));
    await tester.pumpAndSettle();

    expect(find.text('Pay bills from outside Pakistan'), findsOneWidget);
    expect(find.text('K-ELECTRIC'), findsWidgets);
    expect(find.text('AJKED'), findsOneWidget);
    expect(find.text('RWASA'), findsOneWidget);

    await tester.ensureVisible(find.text('K-ELECTRIC'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('K-ELECTRIC').first);
    await tester.pumpAndSettle();

    expect(find.text('Get Bill'), findsOneWidget);
    expect(find.text('Get Duplicate Bill'), findsNothing);
  });
}
