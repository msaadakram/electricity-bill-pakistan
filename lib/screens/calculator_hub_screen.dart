import 'package:flutter/material.dart';

import '../models/company.dart';
import '../services/bill_service.dart';
import '../ui/app_theme.dart';
import '../ui/design.dart';
import '../ui/motion.dart';
import '../widgets/section_heading.dart';
import 'air_conditioner_screen.dart';
import 'battery_life_screen.dart';
import 'bill_web_view_screen.dart';
import 'electricity_bill_screen.dart';
import 'generator_screen.dart';
import 'solar_load_screen.dart';
import 'solar_plant_screen.dart';
import 'water_pump_screen.dart';

class CalculatorHubScreen extends StatelessWidget {
  const CalculatorHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final calculators = <_CalculatorEntry>[
      const _CalculatorEntry(
        title: 'Home Electricity Bill',
        subtitle: 'Estimate daily, monthly and yearly consumption',
        icon: Icons.lightbulb_outline_rounded,
        asset: 'assets/images/ic_bulb.png',
        screen: ElectricityBillScreen(),
      ),
      const _CalculatorEntry(
        title: 'Home Generator Design',
        subtitle: 'Calculate the running load for generator sizing',
        icon: Icons.power_outlined,
        asset: 'assets/images/ic_generator.png',
        screen: GeneratorScreen(),
      ),
      const _CalculatorEntry(
        title: 'Solar Plant For Your Home',
        subtitle: 'Size an inverter, battery bank and solar panels',
        icon: Icons.solar_power_outlined,
        asset: 'assets/images/ic_solar_panel.png',
        screen: SolarPlantScreen(),
      ),
      const _CalculatorEntry(
        title: 'Battery Life Calculator',
        subtitle: 'Estimate backup time from capacity, voltage and load',
        icon: Icons.battery_charging_full_rounded,
        asset: 'assets/images/ic_battery_life.png',
        screen: BatteryLifeScreen(),
      ),
      const _CalculatorEntry(
        title: 'Air Conditioner Size',
        subtitle: 'Find the AC capacity needed for a room',
        icon: Icons.ac_unit_rounded,
        asset: 'assets/images/ic_air_conditioner.png',
        screen: AirConditionerScreen(),
      ),
      const _CalculatorEntry(
        title: 'Water Pump Horsepower',
        subtitle: 'Calculate pump power from flow rate and head',
        icon: Icons.water_drop_outlined,
        asset: 'assets/images/ic_water_pump.png',
        screen: WaterPumpScreen(),
      ),
      const _CalculatorEntry(
        title: 'Solar Panel Load Estimation',
        subtitle: 'Panels needed for the appliances you run',
        icon: Icons.solar_power_outlined,
        asset: 'assets/images/ic_solar_panel.png',
        screen: SolarLoadScreen(),
      ),
      _CalculatorEntry(
        title: 'Net Metering (Pakistan)',
        subtitle: 'Rooftop solar net metering information',
        icon: Icons.electrical_services_outlined,
        asset: 'assets/images/ic_solar_panel.png',
        screen: BillWebViewScreen(
          company: const Company(
            id: 'netmetering',
            name: 'Net Metering (Pakistan)',
            area: '',
            logoAsset: '',
            billCode: '',
          ),
          uri: Uri.parse('http://roshanpakistan.pk/net_metering/'),
          referenceNumber: '',
          userAgent: BillService.keUserAgent,
          appBarTitle: 'Net Metering (Pakistan)',
        ),
      ),
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Calculators')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
        children: [
          const FadeSlideIn(
            child: Eyebrow('Energy calculators', color: AppColors.deepForest),
          ),
          const SizedBox(height: 10),
          const FadeSlideIn(
            delay: Duration(milliseconds: 60),
            child: DisplayHeading(
              lines: [
                DisplayLine('SIZE IT.', color: AppColors.ink),
                // primaryText instead of primary: 5.6:1 on the background
                // instead of primary's 2.2:1.
                DisplayLine('POWER IT.', color: AppColors.primaryText),
              ],
              size: 34,
            ),
          ),
          const SizedBox(height: 10),
          const FadeSlideIn(
            delay: Duration(milliseconds: 120),
            child: SectionHeading(
              'Practical estimates for household electricity planning.',
            ),
          ),
          const SizedBox(height: 18),
          for (var index = 0; index < calculators.length; index++)
            FadeSlideIn(
              delay: Duration(milliseconds: 150 + 60 * index),
              child: Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: PressableScale(
                  child: _CalculatorCard(entry: calculators[index]),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _CalculatorEntry {
  const _CalculatorEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.asset,
    required this.screen,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String asset;
  final Widget screen;
}

class _CalculatorCard extends StatelessWidget {
  const _CalculatorCard({required this.entry});

  final _CalculatorEntry entry;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.card),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          Navigator.of(context)
              .push(AppPageRoute<void>(builder: (context) => entry.screen));
        },
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 14, 14, 14),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: AppColors.pale,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Image.asset(
                  entry.asset,
                  errorBuilder: (context, error, stackTrace) =>
                      Icon(entry.icon, color: AppColors.forest),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.title,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      entry.subtitle,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              const RoundActionButton(
                icon: Icons.arrow_forward_rounded,
                onTap: null,
                size: 36,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
