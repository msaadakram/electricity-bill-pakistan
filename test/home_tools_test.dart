import 'package:billchecker/ui/app_theme.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:billchecker/widgets/home_tools.dart';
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

  testWidgets('tool cards keep their captions and OPEN row at 320dp and 130%', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(960, 3000);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: Scaffold(
          body: SingleChildScrollView(
            child: HomeToolsSection(
              onElectricityBill: () {},
              onGenerator: () {},
              onSolarPlant: () {},
              onSolarLoad: () {},
              onBattery: () {},
              onWaterPump: () {},
              onEnergySaving: () {},
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.text('OPEN'), findsNWidgets(6));
    expect(find.text('Monthly and yearly usage.'), findsOneWidget);
    expect(find.text('Panels for your devices.'), findsOneWidget);
    expect(find.text('Backup time from capacity.'), findsOneWidget);
  });
}
