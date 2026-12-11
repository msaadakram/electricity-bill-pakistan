import 'package:billchecker/data/company_data.dart';
import 'package:billchecker/models/bill_detail.dart';
import 'package:billchecker/models/company.dart';
import 'package:billchecker/screens/air_conditioner_screen.dart';
import 'package:billchecker/screens/battery_life_screen.dart';
import 'package:billchecker/screens/bill_detail_screen.dart';
import 'package:billchecker/screens/calculator_hub_screen.dart';
import 'package:billchecker/screens/electricity_bill_screen.dart';
import 'package:billchecker/screens/energy_saving_screen.dart';
import 'package:billchecker/screens/generator_screen.dart';
import 'package:billchecker/screens/home_screen.dart';
import 'package:billchecker/screens/info_screen.dart';
import 'package:billchecker/screens/reference_screen.dart';
import 'package:billchecker/screens/solar_load_screen.dart';
import 'package:billchecker/screens/solar_plant_screen.dart';
import 'package:billchecker/screens/water_pump_screen.dart';
import 'package:billchecker/services/bill_api_service.dart';
import 'package:billchecker/ui/app_theme.dart';
import 'package:billchecker/ui/motion.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SuccessFetcher implements BillFetcher {
  const _SuccessFetcher();

  @override
  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  }) async {
    return BillInquirySuccess(
      BillDetail.fromBillInfo(<String, dynamic>{
        'CompanyName': 'K-Electric',
        'ConsumerNo': '1234567890',
        'ConsumerName': 'Consumer Name|Aisha Khan;Bill Status|UNPAID',
        'BillStatus': 'UNPAID',
        'BillingMonth': 'February 2026',
        'DueDate': '25-03-2026',
        'PayableAmount': '2450',
      }),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues(<String, String>{});
    AppMotion.ambientOverride = false;
    AppMotion.launchOverride = false;
  });
  tearDown(() {
    AppMotion.ambientOverride = null;
    AppMotion.launchOverride = null;
  });

  const overseasCompany = Company(
    id: 'KESC0001',
    name: 'K-ELECTRIC NEW CONNECTION',
    area: 'Pay from outside Pakistan',
    logoAsset: '',
    billCode: 'KESC0001',
    group: CompanyGroup.overseasBill,
  );

  final screens = <String, Widget>{
    'home': const HomeScreen(),
    'reference': ReferenceScreen(company: pakistanCompanies.first),
    'reference overseas': const ReferenceScreen(company: overseasCompany),
    'calculators': const CalculatorHubScreen(),
    'electricity bill': const ElectricityBillScreen(),
    'generator': const GeneratorScreen(),
    'solar plant': const SolarPlantScreen(),
    'solar load': const SolarLoadScreen(),
    'battery': const BatteryLifeScreen(),
    'air conditioner': const AirConditionerScreen(),
    'water pump': const WaterPumpScreen(),
    'energy saving': const EnergySavingScreen(),
    'about': InfoScreen.about(),
    'disclaimer': InfoScreen.disclaimer(),
    'privacy': InfoScreen.privacy(),
    'bill detail': BillDetailScreen(
      company: overseasCompany,
      referenceNumber: '12345678901234',
      fallbackUri: Uri.parse('https://example.com/pay'),
      fetcher: const _SuccessFetcher(),
    ),
  };

  // (width, height, text scale, label) viewport configurations. Besides
  // the tall 320dp phone, audit fold-cover/split-screen widths and short
  // landscape heights, which earlier audits did not cover.
  const configs = <(double, double, double, String)>[
    (320, 2000, 2.0, '320dp at 200% text'),
    (240, 640, 2.0, '240dp at 200% text'),
    (640, 320, 1.3, 'landscape 640x320 at 130% text'),
  ];

  for (final config in configs) {
    for (final entry in screens.entries) {
      testWidgets('${entry.key} fits ${config.$4}', (tester) async {
        tester.view.physicalSize = Size(config.$1 * 3, config.$2 * 3);
        tester.view.devicePixelRatio = 3;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          MaterialApp(
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light,
            builder: (context, child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(config.$3)),
              child: child!,
            ),
            home: entry.value,
          ),
        );
        await tester.pump(const Duration(milliseconds: 900));
        await tester.pump(const Duration(milliseconds: 900));

        expect(tester.takeException(), isNull, reason: entry.key);
      });
    }
  }
}
