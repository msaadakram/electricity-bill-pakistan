import 'package:billchecker/app.dart';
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
    expect(find.text('13141131538600'), findsOneWidget);
  });

  testWidgets('drawer opens the calculator hub', (tester) async {
    SharedPreferences.setMockInitialValues({});

    await tester.pumpWidget(const BillCheckerApp());
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Electricity Calculators'));
    await tester.pumpAndSettle();

    expect(find.text('Calculators'), findsOneWidget);
    expect(find.text('Home Electricity Bill'), findsOneWidget);
    expect(find.text('Solar Plant For Your Home'), findsOneWidget);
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
