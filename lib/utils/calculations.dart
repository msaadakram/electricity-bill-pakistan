import 'dart:math' as math;

class ApplianceUsage {
  const ApplianceUsage({
    required this.name,
    required this.watts,
    required this.quantity,
    required this.hoursPerDay,
  });

  final String name;
  final double watts;
  final double quantity;
  final double hoursPerDay;

  double get dailyKwh => watts * quantity * hoursPerDay / 1000;
  double get runningWatts => watts * quantity;
}

class ElectricityEstimate {
  const ElectricityEstimate({
    required this.dailyKwh,
    required this.weeklyKwh,
    required this.monthlyKwh,
    required this.yearlyKwh,
    required this.dailyCost,
    required this.weeklyCost,
    required this.monthlyCost,
    required this.yearlyCost,
  });

  final double dailyKwh;
  final double weeklyKwh;
  final double monthlyKwh;
  final double yearlyKwh;
  final double dailyCost;
  final double weeklyCost;
  final double monthlyCost;
  final double yearlyCost;
}

/// Result of the original app's Solar Plant calculator, in base units
/// (watts / volts / amp-hours):
/// inverter = load × 1.25; single-battery backup = Ah × V / load;
/// charging current = Ah / 10; batteries needed = required backup /
/// single-battery backup; solar wattage = V × charging × batteries;
/// panels = solar wattage / panel watt (and the same again with the
/// connected load added).
class SolarPlantEstimate {
  const SolarPlantEstimate({
    required this.inverterWatts,
    required this.backupHoursSingleBattery,
    required this.chargingCurrentAmps,
    required this.batteryCount,
    required this.solarWattage,
    required this.panelCount,
    required this.solarWattageWithConnectedLoad,
    required this.panelCountWithConnectedLoad,
  });

  final double inverterWatts;
  final double backupHoursSingleBattery;
  final double chargingCurrentAmps;

  /// Raw (unrounded) battery count; the UI rounds it for display like
  /// the original app's `DecimalFormat("####")`.
  final double batteryCount;
  final double solarWattage;
  final double panelCount;
  final double solarWattageWithConnectedLoad;
  final double panelCountWithConnectedLoad;

  bool get isFinite =>
      inverterWatts.isFinite &&
      backupHoursSingleBattery.isFinite &&
      chargingCurrentAmps.isFinite &&
      batteryCount.isFinite &&
      solarWattage.isFinite &&
      panelCount.isFinite &&
      solarWattageWithConnectedLoad.isFinite &&
      panelCountWithConnectedLoad.isFinite;
}

double _positive(double value) => math.max(0, value);

// ---------------------------------------------------------------------------
// Unit conversions ported from the original app's UnitConvertor: the
// watt / ampere-hour / voltage unit spinners share this prefix table
// (base, milli, micro, nano, pico, kilo, mega, giga), and lengths convert
// to feet with these factors (ft, m, cm, mm, yd, in).
// ---------------------------------------------------------------------------

const List<double> unitPrefixMultipliers = [
  1.0,
  0.001,
  1.0e-6,
  1.0e-9,
  1.0e-12,
  1000.0,
  1000000.0,
  1.0e9,
];

const List<double> lengthToFeetFactors = [
  1.0,
  3.28084,
  0.0328084,
  0.00328084,
  3.000000096,
  0.083333336,
];

double _factorAt(List<double> factors, int index) =>
    factors[index.clamp(0, factors.length - 1)];

/// Unit spinner labels from the original app's resources, in the same
/// order as [unitPrefixMultipliers] / [lengthToFeetFactors].
const List<String> wattUnitLabels = [
  'W',
  'mW',
  'µW',
  'nW',
  'pW',
  'KW',
  'MW',
  'GW',
];
const List<String> ampereHourUnitLabels = [
  'Ah',
  'mAh',
  'µAh',
  'nAh',
  'pAh',
  'KAh',
  'MAh',
  'GAh',
];
const List<String> ampereUnitLabels = [
  'A',
  'mA',
  'µA',
  'nA',
  'pA',
  'KA',
  'MA',
  'GA',
];
const List<String> voltageUnitLabels = [
  'V',
  'mV',
  'µV',
  'nV',
  'pV',
  'KV',
  'MV',
  'GV',
];
const List<String> lengthUnitLabels = ['ft', 'm', 'cm', 'mm', 'yrd', 'inch'];

/// Multiplies [value] from the unit at [unitIndex] (W/mW/µW/...,
/// Ah/mAh/..., V/mV/...) into the base unit.
double prefixedValue(double value, int unitIndex) =>
    value * _factorAt(unitPrefixMultipliers, unitIndex);

/// Converts a length in the unit at [unitIndex] (ft/m/cm/mm/yd/in) to feet.
double lengthToFeet(double value, int unitIndex) =>
    value * _factorAt(lengthToFeetFactors, unitIndex);

/// Litres-per-minute to gallons-per-minute factor used by the original
/// water-pump calculator's discharge unit spinner.
const double litresPerMinuteToGallonsRate = 0.264172;

/// Solar-load panel count exactly as the original app computes it:
/// `round(totalWatts / panelWatt) + 1` for a non-empty load.
int solarLoadPanelsNeeded({
  required double totalWatts,
  required double panelWatt,
}) {
  if (totalWatts <= 0 ||
      panelWatt <= 0 ||
      !totalWatts.isFinite ||
      !panelWatt.isFinite) {
    return 0;
  }
  final ratio = totalWatts / panelWatt;
  if (!ratio.isFinite) {
    return 0;
  }
  return ratio.round() + 1;
}

enum BatteryWiring { single, series, parallel }

class BatteryBackupEstimate {
  const BatteryBackupEstimate({
    required this.hours,
    required this.totalCapacityAh,
    required this.totalVoltage,
  });

  final double hours;
  final double totalCapacityAh;
  final double totalVoltage;
}

/// Battery bank backup time for the given wiring, as the original app
/// computes it: total amp-hours × total volts / load watts.
///
/// Series wiring multiplies voltage and keeps capacity, parallel wiring
/// multiplies capacity and keeps voltage, and a single battery ignores
/// the count. (The original's discharge/efficiency fields are decorative
/// and never enter the formula.)
BatteryBackupEstimate estimateBatteryBackup({
  required int batteryCount,
  required double batteryCapacityAh,
  required double batteryVoltage,
  required double loadWatts,
  required BatteryWiring wiring,
}) {
  final count = wiring == BatteryWiring.single ? 1 : math.max(1, batteryCount);
  final totalCapacity = wiring == BatteryWiring.parallel
      ? batteryCapacityAh * count
      : batteryCapacityAh;
  final totalVoltage = wiring == BatteryWiring.series
      ? batteryVoltage * count
      : batteryVoltage;
  final energyWh = totalCapacity * totalVoltage;
  return BatteryBackupEstimate(
    hours: loadWatts <= 0 ? 0 : energyWh / loadWatts,
    totalCapacityAh: totalCapacity,
    totalVoltage: totalVoltage,
  );
}

ElectricityEstimate estimateElectricityBill(
  Iterable<ApplianceUsage> appliances,
  double unitPrice,
) {
  var dailyKwh = 0.0;
  for (final appliance in appliances) {
    dailyKwh += appliance.dailyKwh;
  }

  final weeklyKwh = dailyKwh * 7;
  final monthlyKwh = dailyKwh * 30;
  final yearlyKwh = monthlyKwh * 12;
  final safePrice = _positive(unitPrice);

  return ElectricityEstimate(
    dailyKwh: dailyKwh,
    weeklyKwh: weeklyKwh,
    monthlyKwh: monthlyKwh,
    yearlyKwh: yearlyKwh,
    dailyCost: dailyKwh * safePrice,
    weeklyCost: weeklyKwh * safePrice,
    monthlyCost: monthlyKwh * safePrice,
    yearlyCost: yearlyKwh * safePrice,
  );
}

/// Generator running load: sum of watts × quantity (usage hours and
/// starting surges are not factored in, matching the original app).
double generatorSizeWatts(Iterable<ApplianceUsage> appliances) {
  var total = 0.0;
  for (final appliance in appliances) {
    total += appliance.runningWatts;
  }
  return total;
}

double requiredAcTons({
  required double lengthFeet,
  required double widthFeet,
  required double heightFeet,
  required int people,
}) {
  final roomVolume = lengthFeet * widthFeet * heightFeet;
  final peopleAllowance = people > 2 ? people * 0.05 : 0.0;
  return (roomVolume / 1000) + peopleAllowance;
}

/// Hydraulic pump power: (GPM × head feet) / 3960 horsepower, converted
/// to the requested unit. No efficiency factor, like the original.
double waterPumpPower({
  required double flowGallonsPerMinute,
  required double headFeet,
  required PumpPowerUnit outputUnit,
}) {
  final hydraulicHorsepower = (flowGallonsPerMinute * headFeet) / 3960;
  return switch (outputUnit) {
    PumpPowerUnit.horsepower => hydraulicHorsepower,
    PumpPowerUnit.watts => hydraulicHorsepower * 745.7,
    PumpPowerUnit.kilowatts => hydraulicHorsepower * 745.7 / 1000,
  };
}

enum PumpPowerUnit { horsepower, watts, kilowatts }

/// The original Solar Plant calculator in base units (screens convert
/// the entered spinner-unit values first):
/// inverter = load × 1.25, backup of one battery = Ah × V / load,
/// charging current = Ah / 10, batteries needed = required backup /
/// single-battery backup, solar wattage = V × charging × batteries,
/// panels = solar wattage / panel watt (plus connected load variant).
SolarPlantEstimate estimateSolarPlant({
  required double totalLoadWatts,
  required double batteryVoltage,
  required double batteryCapacityAh,
  required double requiredBackupHours,
  required double panelWatt,
  required double connectedLoad,
}) {
  final inverterWatts = totalLoadWatts * 1.25;
  final backupSingle = totalLoadWatts <= 0
      ? 0.0
      : batteryCapacityAh * batteryVoltage / totalLoadWatts;
  final chargingCurrent = batteryCapacityAh / 10;
  final batteries = backupSingle <= 0
      ? 0.0
      : requiredBackupHours / backupSingle;
  final solarWattage = batteryVoltage * chargingCurrent * batteries;
  final validPanel = panelWatt > 0 && panelWatt.isFinite;
  final panels = validPanel ? solarWattage / panelWatt : 0.0;
  final solarWithLoad = solarWattage + connectedLoad;
  final panelsWithLoad = validPanel ? solarWithLoad / panelWatt : 0.0;

  return SolarPlantEstimate(
    inverterWatts: inverterWatts,
    backupHoursSingleBattery: backupSingle,
    chargingCurrentAmps: chargingCurrent,
    batteryCount: batteries,
    solarWattage: solarWattage,
    panelCount: panels,
    solarWattageWithConnectedLoad: solarWithLoad,
    panelCountWithConnectedLoad: panelsWithLoad,
  );
}
