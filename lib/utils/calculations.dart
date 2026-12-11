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

class SolarPlantEstimate {
  const SolarPlantEstimate({
    required this.inverterKw,
    required this.backupHours,
    required this.panelCount,
    required this.panelKw,
  });

  final double inverterKw;
  final double backupHours;
  final int panelCount;
  final double panelKw;
}

double _positive(double value) => math.max(0, value);

/// Number of solar panels needed to carry [totalWatts] with panels rated at
/// [panelWatt]. Rounds up, so an exact multiple does not add a spare panel.
int solarPanelsNeeded({required double totalWatts, required double panelWatt}) {
  if (totalWatts <= 0 ||
      panelWatt <= 0 ||
      !totalWatts.isFinite ||
      !panelWatt.isFinite) {
    return 0;
  }
  final panels = totalWatts / panelWatt;
  return panels.isFinite ? panels.ceil() : 0;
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

/// Battery bank backup time for the given wiring.
///
/// Series wiring multiplies voltage and keeps capacity, parallel wiring
/// multiplies capacity and keeps voltage, and a single battery ignores the
/// count.
BatteryBackupEstimate estimateBatteryBackup({
  required int batteryCount,
  required double batteryCapacityAh,
  required double batteryVoltage,
  required double efficiency,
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
  final energyWh = totalCapacity * totalVoltage * efficiency;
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

SolarPlantEstimate estimateSolarPlant({
  required double numberOfBatteries,
  required double loadWatts,
  required double batteryCapacityAh,
  required double batteryVoltage,
  required double efficiency,
  required double panelWatt,
  required double sunHours,
}) {
  final safeBatteries = math.max(1.0, numberOfBatteries);
  final storedEnergyWh = batteryCapacityAh * batteryVoltage * safeBatteries;
  // The calculator accepts any efficiency above 0%, so the helper must not
  // silently raise small values to a 10% floor. NaN is treated as zero and an
  // efficiency above 100% is capped at 100%.
  final safeEfficiency = efficiency.isNaN ? 0.0 : efficiency.clamp(0.0, 1.0);
  final usableEnergyWh = storedEnergyWh * safeEfficiency;
  final backupHours = loadWatts <= 0 ? 0.0 : usableEnergyWh / loadWatts;
  final dailyEnergyKwh = loadWatts * sunHours / 1000;
  final validPanelWatt = panelWatt > 0 && panelWatt.isFinite;
  final rawPanelCount =
      dailyEnergyKwh <= 0 || !dailyEnergyKwh.isFinite || !validPanelWatt
      ? 0.0
      : dailyEnergyKwh * 1000 / panelWatt;
  final panelCount = rawPanelCount.isFinite ? rawPanelCount.ceil() : 0;

  return SolarPlantEstimate(
    inverterKw: loadWatts / 1000 * 1.25,
    backupHours: backupHours,
    panelCount: panelCount,
    panelKw: validPanelWatt ? panelCount * panelWatt / 1000 : 0,
  );
}
