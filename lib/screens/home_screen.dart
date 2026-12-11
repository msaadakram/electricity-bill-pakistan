import 'package:flutter/material.dart';

import '../data/company_data.dart';
import '../models/company.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../widgets/app_drawer.dart';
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
import 'info_screen.dart';
import 'reference_screen.dart';
import 'solar_load_screen.dart';
import 'solar_plant_screen.dart';
import 'water_pump_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _companySectionKey = GlobalKey();
  bool _outsidePakistan = false;

  List<Company> get _companies => _outsidePakistan
      ? [...overseasBillCompanies, ...overseasCompanies]
      : pakistanCompanies;

  void _openCompany(Company company) {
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
    return Scaffold(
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
                setState(() => _outsidePakistan = value);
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
    );
  }
}
