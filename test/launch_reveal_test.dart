import 'package:billchecker/app.dart';
import 'package:billchecker/ui/motion.dart';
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
}
