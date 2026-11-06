import 'package:flutter/material.dart';

class ApplianceDefinition {
  const ApplianceDefinition({
    required this.name,
    required this.defaultWatts,
    required this.icon,
  });

  final String name;
  final double defaultWatts;
  final IconData icon;
}

const List<ApplianceDefinition> applianceDefinitions = [
  ApplianceDefinition(
    name: 'Refrigerator',
    defaultWatts: 350,
    icon: Icons.kitchen_outlined,
  ),
  ApplianceDefinition(
    name: 'Washing Machine',
    defaultWatts: 800,
    icon: Icons.local_laundry_service_outlined,
  ),
  ApplianceDefinition(
    name: 'Television / LCD',
    defaultWatts: 250,
    icon: Icons.tv_outlined,
  ),
  ApplianceDefinition(
    name: 'Water Pump',
    defaultWatts: 700,
    icon: Icons.water_outlined,
  ),
  ApplianceDefinition(
    name: 'Iron',
    defaultWatts: 1000,
    icon: Icons.iron_outlined,
  ),
  ApplianceDefinition(
    name: 'Fans',
    defaultWatts: 100,
    icon: Icons.air_outlined,
  ),
  ApplianceDefinition(
    name: 'Heaters',
    defaultWatts: 1500,
    icon: Icons.device_thermostat_outlined,
  ),
  ApplianceDefinition(
    name: 'Geyser',
    defaultWatts: 2000,
    icon: Icons.hot_tub_outlined,
  ),
  ApplianceDefinition(
    name: 'Lights',
    defaultWatts: 100,
    icon: Icons.lightbulb_outline_rounded,
  ),
  ApplianceDefinition(
    name: 'Microwave Oven',
    defaultWatts: 800,
    icon: Icons.microwave_outlined,
  ),
  ApplianceDefinition(
    name: 'Air Cooler',
    defaultWatts: 200,
    icon: Icons.ac_unit_outlined,
  ),
  ApplianceDefinition(
    name: 'Computer',
    defaultWatts: 250,
    icon: Icons.computer_outlined,
  ),
  ApplianceDefinition(
    name: 'Printer',
    defaultWatts: 300,
    icon: Icons.print_outlined,
  ),
  ApplianceDefinition(
    name: 'Coffee Maker',
    defaultWatts: 800,
    icon: Icons.coffee_outlined,
  ),
  ApplianceDefinition(
    name: 'Dishwasher',
    defaultWatts: 1200,
    icon: Icons.countertops_outlined,
  ),
  ApplianceDefinition(
    name: 'Air Conditioner (AC)',
    defaultWatts: 1500,
    icon: Icons.ac_unit_rounded,
  ),
  ApplianceDefinition(
    name: 'Cloth Dryer',
    defaultWatts: 1000,
    icon: Icons.dry_cleaning_outlined,
  ),
];
