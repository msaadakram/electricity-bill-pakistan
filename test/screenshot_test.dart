import 'package:billchecker/data/company_data.dart';
import 'package:billchecker/models/bill_detail.dart';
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
import 'package:billchecker/widgets/home_companies.dart';
import 'package:billchecker/widgets/home_footer.dart';
import 'package:billchecker/widgets/home_how_it_works.dart';
import 'package:billchecker/widgets/home_tools.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _surfaceKey = ValueKey('capture-surface');

const _imageAssets = <String>[
  'assets/images/brand_mark.png',
  'assets/images/calculating_electricity.png',
  'assets/images/ic_air_conditioner.png',
  'assets/images/ic_ajk_bill.jpg',
  'assets/images/ic_battery_life.png',
  'assets/images/ic_bulb.png',
  'assets/images/ic_disclaimer.png',
  'assets/images/ic_energy_sav.png',
  'assets/images/ic_generator.png',
  'assets/images/ic_privacy_policy.png',
  'assets/images/ic_solar_panel.png',
  'assets/images/ic_sundar_bill.png',
  'assets/images/ic_water_pump.png',
  'assets/images/fesco.png',
  'assets/images/gepco.jpg',
  'assets/images/hazeco_logo.png',
  'assets/images/hesco.jpg',
  'assets/images/iesco.jpg',
  'assets/images/ke_logo.png',
  'assets/images/lesco.jpg',
  'assets/images/mepco_logo.webp',
  'assets/images/pesco.webp',
  'assets/images/qesco.webp',
  'assets/images/sepco.jpg',
  'assets/images/tesco.jpg',
];

Future<void> _precacheImages(WidgetTester tester) async {
  final context = tester.element(find.byKey(_surfaceKey));
  await tester.runAsync(() async {
    for (final asset in _imageAssets) {
      try {
        await precacheImage(AssetImage(asset), context);
      } catch (error) {
        debugPrint('precache skipped $asset: $error');
      }
    }
  });
  await tester.pumpAndSettle();
}

Future<void> _loadFonts() async {
  const families = {
    'ArchivoBlack': ['assets/fonts/ArchivoBlack-400.ttf'],
    'PlusJakartaSans': [
      'assets/fonts/PlusJakartaSans-400.ttf',
      'assets/fonts/PlusJakartaSans-500.ttf',
      'assets/fonts/PlusJakartaSans-600.ttf',
      'assets/fonts/PlusJakartaSans-700.ttf',
      'assets/fonts/PlusJakartaSans-800.ttf',
    ],
  };
  for (final entry in families.entries) {
    final loader = FontLoader(entry.key);
    for (final path in entry.value) {
      loader.addFont(rootBundle.load(path));
    }
    await loader.load();
  }

  final iconLoader = FontLoader('MaterialIcons')
    ..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
  await iconLoader.load();
}

Future<void> _writeShot(WidgetTester tester, String name) async {
  await expectLater(find.byKey(_surfaceKey), matchesGoldenFile('shots/$name.png'));
}

class _StubFetcher implements BillFetcher {
  const _StubFetcher();

  @override
  Future<BillInquiryResult> fetchBill({
    required String companyCode,
    required String referenceNumber,
  }) async {
    return const BillInquirySuccess(
      BillDetail(
        company: 'Lesco',
        consumerName: 'Muhammad Ali',
        consumerNumber: '42100234567',
        status: 'UNPAID',
        billingMonth: '03/2026',
        dueDate: '20 Apr 2026',
        payableBeforeDueDate: '2,450',
        payableAfterDueDate: '2,700',
        applicableCharges: '150',
        fedPayment: '12',
        totalPayable: '2,450',
      ),
    );
  }
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  Future<void> pumpSurface(WidgetTester tester, Widget child) async {
    await tester.pumpWidget(
      RepaintBoundary(
        key: _surfaceKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _precacheImages(tester);
  }

  Future<void> capture(
    WidgetTester tester,
    String name, {
    double scrollTo = 0,
    double scrollBy = 0,
  }) async {
    if (scrollTo > 0) {
      await tester.drag(
        find.byType(Scrollable).first,
        Offset(0, -scrollTo),
      );
      await tester.pumpAndSettle();
    }
    if (scrollBy > 0) {
      await tester.drag(
        find.byType(Scrollable).first,
        Offset(0, -scrollBy),
      );
      await tester.pumpAndSettle();
    }
    await _writeShot(tester, name);
  }

  Future<void> scrollToSection(WidgetTester tester, Finder finder) async {
    await tester.scrollUntilVisible(
      finder,
      320,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
  }

  testWidgets('capture home', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();

    await tester.pumpWidget(
      RepaintBoundary(
        key: _surfaceKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _precacheImages(tester);

    await capture(tester, 'home_01_hero');
    await capture(tester, 'home_02_preview', scrollBy: 430);

    await scrollToSection(tester, find.byType(HomeCompanySection));
    await capture(tester, 'home_03_companies');
    await capture(tester, 'home_04_grid', scrollBy: 430);

    await scrollToSection(tester, find.byType(HomeHowItWorks));
    await capture(tester, 'home_05_dark');
    await capture(tester, 'home_06_dark2', scrollBy: 520);

    await scrollToSection(tester, find.byType(HomeToolsSection));
    await capture(tester, 'home_07_tools');
    await capture(tester, 'home_08_tools_grid', scrollBy: 430);

    await scrollToSection(tester, find.byType(HomeFooter));
    await capture(tester, 'home_09_footer');
  });

  testWidgets('capture drawer', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();

    await tester.pumpWidget(
      RepaintBoundary(
        key: _surfaceKey,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          home: const HomeScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await _precacheImages(tester);

    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    await _writeShot(tester, 'drawer_01');
  });

  testWidgets('capture calculator hub', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();
    await pumpSurface(tester, const CalculatorHubScreen());
    await capture(tester, 'calc_01_hub');
    await capture(tester, 'calc_02_hub_bottom', scrollBy: 900);
  });

  testWidgets('capture reference screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();
    final company = pakistanCompanies.firstWhere(
      (item) => item.name == 'LESCO',
      orElse: () => pakistanCompanies.first,
    );
    await pumpSurface(tester, ReferenceScreen(company: company));
    await capture(tester, 'ref_01');
  });

  testWidgets('capture bill detail', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();
    final company = pakistanCompanies.firstWhere(
      (item) => item.name == 'LESCO',
      orElse: () => pakistanCompanies.first,
    );
    await pumpSurface(
      tester,
      BillDetailScreen(
        company: company,
        referenceNumber: '42100234567',
        fallbackUri: Uri.parse('https://example.com'),
        fetcher: const _StubFetcher(),
      ),
    );
    await capture(tester, 'bill_01_detail');

    tester.view.physicalSize = const Size(1080, 1500);
    await tester.pumpAndSettle();
    await capture(tester, 'bill_02_detail_bottom', scrollBy: 1200);
  });

  testWidgets('capture calculators', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();

    await pumpSurface(tester, const ElectricityBillScreen());
    await capture(tester, 'calc_electricity_bill');

    await pumpSurface(tester, const GeneratorScreen());
    await capture(tester, 'calc_generator');

    await pumpSurface(tester, const SolarPlantScreen());
    await capture(tester, 'calc_solar_plant');

    await pumpSurface(tester, const BatteryLifeScreen());
    await capture(tester, 'calc_battery');

    await pumpSurface(tester, const AirConditionerScreen());
    await capture(tester, 'calc_ac');

    await pumpSurface(tester, const WaterPumpScreen());
    await capture(tester, 'calc_water_pump');

    await pumpSurface(tester, const SolarLoadScreen());
    await capture(tester, 'calc_solar_load');

    await pumpSurface(tester, const EnergySavingScreen());
    await capture(tester, 'energy_saving');
  });

  testWidgets('capture info screen', (tester) async {
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    await _loadFonts();
    await pumpSurface(tester, InfoScreen.about());
    await capture(tester, 'info_about');

    await pumpSurface(tester, InfoScreen.disclaimer());
    await capture(tester, 'info_disclaimer');

    await pumpSurface(tester, InfoScreen.privacy());
    await capture(tester, 'info_privacy');
  });
}
