import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/company_data.dart';
import '../models/company.dart';
import '../services/bill_service.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../widgets/app_drawer.dart';
import '../widgets/rate_us_dialog.dart';
import '../widgets/home_companies.dart';
import '../widgets/home_footer.dart';
import '../widgets/home_hero.dart';
import '../widgets/home_how_it_works.dart';
import '../widgets/home_tools.dart';
import 'battery_life_screen.dart';
import 'calculator_hub_screen.dart';
import 'electricity_bill_screen.dart';
import 'energy_saving_screen.dart';
import 'generator_screen.dart';
import 'bill_web_view_screen.dart';
import 'info_screen.dart';
import 'reference_screen.dart';
import 'solar_load_screen.dart';
import 'solar_plant_screen.dart';
import 'water_pump_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  /// The original app shows a disclaimer dialog on first launch and an
  /// "outside Pakistan?" dialog until answered. Skipped under
  /// `flutter test` (like the launch reveal) so widget tests start on
  /// the plain home screen; tests can flip this flag to exercise them.
  static bool skipFirstRunDialogsForTesting = Platform.environment.containsKey(
    'FLUTTER_TEST',
  );

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _companySectionKey = GlobalKey();
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _outsidePakistan = false;

  List<Company> get _companies => _outsidePakistan
      ? [...overseasBillCompanies, ...overseasCompanies]
      : pakistanCompanies;

  @override
  void initState() {
    super.initState();
    unawaited(_loadOutsidePreference());
    unawaited(_maybeShowFirstRunDialogs());
  }

  Future<void> _loadOutsidePreference() async {
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }
    final outside = preferences.getBool('app_outside') ?? false;
    if (outside != _outsidePakistan) {
      setState(() => _outsidePakistan = outside);
    }
  }

  Future<void> _setOutsidePakistan(bool value) async {
    setState(() => _outsidePakistan = value);
    final preferences = await SharedPreferences.getInstance();
    await preferences.setBool('app_outside', value);
  }

  Future<void> _maybeShowFirstRunDialogs() async {
    if (HomeScreen.skipFirstRunDialogsForTesting) {
      return;
    }
    // Let the first frame (and launch reveal) settle before blocking UI.
    await WidgetsBinding.instance.endOfFrame;
    if (!mounted) {
      return;
    }
    final preferences = await SharedPreferences.getInstance();
    if (!mounted) {
      return;
    }
    if (preferences.getBool('is_first_time') ?? true) {
      await _showFirstRunDisclaimer(preferences);
    }
    if (!mounted) {
      return;
    }
    if (preferences.getBool('show_pakistan_dialog') ?? true) {
      await _showOutsidePakistanDialog(preferences);
    }
  }

  Future<void> _showFirstRunDisclaimer(SharedPreferences preferences) async {
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Disclaimer'),
        content: const SingleChildScrollView(
          child: Text(
            'The app doesn’t represent a government entity. Our app is '
            'merely a source of showing electricity bills to the users for '
            'their convenience. We only serves the purpose of an online '
            'electricity bill viewer. Our app is solely made for the '
            'convenience of user. The Data shown in the app is available '
            'online for the general public. The information presented in '
            'this application about Electricity Bill is taken from '
            'different websites Online is taken directly from the '
            'respective websites of the concerned Sites. The author of '
            'this application assumes no liability or responsibility for '
            'any errors or omissions in the content thus displayed and it '
            'does not reflect the genuineness of the bill or its documents '
            '/ information. The Information presented is not applicable '
            'for any court and there is no responsibility of '
            'Developers/Software owner in any case or accident. \n '
            'official provider websites: \n '
            'IESCO: https://www.iesco.com.pk \n'
            'LESCO: https://www.lesco.gov.pk \n'
            'GEPCO: https://www.gepco.com.pk \n'
            'FESCO: https://www.fesco.com.pk \n'
            'MEPCO: https://www.mepco.com.pk \n'
            'K-Electric: https://www.ke.com.pk',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () async {
              await preferences.setBool('is_first_time', false);
              if (!context.mounted) {
                return;
              }
              Navigator.of(context).pop();
              await launchUrl(
                Uri.parse(
                  'https://play.google.com/store/apps/developer?id=Finance+Club',
                ),
                mode: LaunchMode.externalApplication,
              );
            },
            child: const Text('More Apps'),
          ),
          TextButton(
            onPressed: () async {
              await preferences.setBool('is_first_time', false);
              if (context.mounted) {
                Navigator.of(context).pop();
              }
            },
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showOutsidePakistanDialog(SharedPreferences preferences) async {
    final answer = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Are you currently outside Pakistan?'),
        content: const Text('If you are outside Pakistan, please select YES.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('NO'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('YES'),
          ),
        ],
      ),
    );
    if (answer == null || !mounted) {
      return;
    }
    await preferences.setBool('show_pakistan_dialog', false);
    await _setOutsidePakistan(answer);
  }

  Future<void> _showExitDialog() async {
    final rate = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('THANK YOU !'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset('assets/images/brand_mark.png', width: 56, height: 56),
            const SizedBox(height: 10),
            const Text(
              'Would you like to Rate Us ?',
              textAlign: TextAlign.center,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('NO'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Rate'),
          ),
        ],
      ),
    );
    if (!mounted) {
      return;
    }
    if (rate ?? false) {
      await showRateUsDialog(context, exitAfter: true);
    } else {
      await SystemNavigator.pop();
    }
  }

  void _openCompany(Company company) {
    // K-Electric (Pakistan list) opens its portal directly in the
    // original app — no reference-number screen.
    if (company.id == 'KESC0001' && company.isPakistan) {
      _push(
        BillWebViewScreen(
          company: company,
          uri: BillService.keDirectUri,
          referenceNumber: '',
          userAgent: BillService.keUserAgent,
        ),
      );
      return;
    }
    Navigator.of(context).push(
      AppPageRoute<void>(
        builder: (context) => ReferenceScreen(company: company),
      ),
    );
  }

  void _handleDrawerAction(DrawerAction action) {
    switch (action) {
      case DrawerAction.calculators:
        _push(const CalculatorHubScreen());
      case DrawerAction.energySaving:
        _push(const EnergySavingScreen());
      case DrawerAction.about:
        _push(InfoScreen.about());
      case DrawerAction.disclaimer:
        _push(InfoScreen.disclaimer());
      case DrawerAction.privacy:
        _push(InfoScreen.privacy());
    }
  }

  void _push(Widget screen) {
    Navigator.of(context)
        .push(AppPageRoute<void>(builder: (context) => screen));
  }

  void _scrollToCompanies() {
    final target = _companySectionKey.currentContext;
    if (target == null) {
      return;
    }
    Scrollable.ensureVisible(
      target,
      duration: const Duration(milliseconds: 520),
      curve: Curves.easeOutCubic,
      alignment: 0.02,
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      // Original behaviour: back closes the drawer first, then shows the
      // "Would you like to Rate Us?" exit dialog instead of exiting.
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        final scaffoldState = _scaffoldKey.currentState;
        if (scaffoldState?.isDrawerOpen ?? false) {
          scaffoldState?.closeDrawer();
          return;
        }
        unawaited(_showExitDialog());
      },
      child: Scaffold(
        key: _scaffoldKey,
        backgroundColor: AppColors.background,
        appBar: AppBar(
          titleSpacing: 14,
          title: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 30,
                height: 30,
                padding: const EdgeInsets.all(3),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Image.asset('assets/images/brand_mark.png'),
              ),
              const SizedBox(width: 9),
              const Flexible(
                child: Text(
                  'Electricity Bill Pakistan',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: AppTheme.bodyFont,
                    color: AppColors.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
              ),
            ],
          ),
        ),
        drawer: AppDrawer(onAction: _handleDrawerAction),
        body: ListView(
          padding: EdgeInsets.zero,
          children: [
            ScrollReveal(
              child: HomeHero(
                onFindCompany: _scrollToCompanies,
                onCalculators: () => _push(const CalculatorHubScreen()),
                pakistanCount: pakistanCompanies.length,
                overseasCount:
                    overseasBillCompanies.length + overseasCompanies.length,
              ),
            ),
            TickerStrip(
              items: [
                '${pakistanCompanies.length + overseasCompanies.length + overseasBillCompanies.length} supported providers',
                'Duplicate bills',
                'Solar & generator tools',
                'Energy saving tips',
                'Works outside Pakistan',
              ],
            ),
            ScrollReveal(
              child: HomeCompanySection(
                key: _companySectionKey,
                companies: _companies,
                outsidePakistan: _outsidePakistan,
                onOutsidePakistanChanged: (value) {
                  unawaited(_setOutsidePakistan(value));
                },
                onCompanyTap: _openCompany,
              ),
            ),
            const ScrollReveal(child: HomeHowItWorks()),
            ScrollReveal(
              child: HomeToolsSection(
                onElectricityBill: () => _push(const ElectricityBillScreen()),
                onGenerator: () => _push(const GeneratorScreen()),
                onSolarPlant: () => _push(const SolarPlantScreen()),
                onSolarLoad: () => _push(const SolarLoadScreen()),
                onBattery: () => _push(const BatteryLifeScreen()),
                onWaterPump: () => _push(const WaterPumpScreen()),
                onEnergySaving: () => _push(const EnergySavingScreen()),
              ),
            ),
            ScrollReveal(
              child: HomeFooter(
                onAbout: () => _push(InfoScreen.about()),
                onDisclaimer: () => _push(InfoScreen.disclaimer()),
                onPrivacy: () => _push(InfoScreen.privacy()),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
