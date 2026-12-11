import 'package:billchecker/utils/calculations.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('electricity estimate', () {
    test('uses the original daily, weekly, monthly and yearly periods', () {
      const appliances = [
        ApplianceUsage(name: 'Fans', watts: 100, quantity: 2, hoursPerDay: 3),
        ApplianceUsage(name: 'Lights', watts: 60, quantity: 5, hoursPerDay: 4),
      ];

      final estimate = estimateElectricityBill(appliances, 50);

      expect(estimate.dailyKwh, closeTo(1.8, 0.0001));
      expect(estimate.weeklyKwh, closeTo(12.6, 0.0001));
      expect(estimate.monthlyKwh, closeTo(54, 0.0001));
      expect(estimate.yearlyKwh, closeTo(648, 0.0001));
      expect(estimate.monthlyCost, closeTo(2700, 0.0001));
    });

    test('generator size uses running watts rather than usage hours', () {
      const appliances = [
        ApplianceUsage(name: 'Pump', watts: 700, quantity: 1, hoursPerDay: 8),
      ];

      expect(generatorSizeWatts(appliances), 700);
    });
  });

  group('solar load panel count', () {
    test('rounds the quotient and adds one panel, like the original', () {
      // Math.round(1000 / 375) + 1 = 3 + 1.
      expect(solarLoadPanelsNeeded(totalWatts: 1000, panelWatt: 375), 4);
      // Exact multiples still get the original's +1.
      expect(solarLoadPanelsNeeded(totalWatts: 3750, panelWatt: 375), 11);
      expect(solarLoadPanelsNeeded(totalWatts: 750, panelWatt: 375), 3);
    });

    test('returns zero for an empty load or an unusable panel rating', () {
      expect(solarLoadPanelsNeeded(totalWatts: 0, panelWatt: 375), 0);
      expect(solarLoadPanelsNeeded(totalWatts: 500, panelWatt: 0), 0);
      expect(
        solarLoadPanelsNeeded(totalWatts: double.infinity, panelWatt: 375),
        0,
      );
      expect(solarLoadPanelsNeeded(totalWatts: 1e308, panelWatt: 1e-308), 0);
    });
  });

  group('battery backup', () {
    test('a single battery ignores the battery count', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 9,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        loadWatts: 500,
        wiring: BatteryWiring.single,
      );

      expect(estimate.totalCapacityAh, 100);
      expect(estimate.totalVoltage, 12);
      expect(estimate.hours, closeTo(2.4, 0.0001));
    });

    test('series wiring multiplies voltage and keeps capacity', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 2,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        loadWatts: 500,
        wiring: BatteryWiring.series,
      );

      expect(estimate.totalCapacityAh, 100);
      expect(estimate.totalVoltage, 24);
      expect(estimate.hours, closeTo(4.8, 0.0001));
    });

    test('parallel wiring multiplies capacity and keeps voltage', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 2,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        loadWatts: 500,
        wiring: BatteryWiring.parallel,
      );

      expect(estimate.totalCapacityAh, 200);
      expect(estimate.totalVoltage, 12);
      expect(estimate.hours, closeTo(4.8, 0.0001));
    });

    test('a zero load yields zero hours instead of infinity', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 1,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        loadWatts: 0,
        wiring: BatteryWiring.single,
      );

      expect(estimate.hours, 0);
    });

    test('unit prefixes convert into base units', () {
      // 100000 mAh = 100 Ah; 12000 mV = 12 V; 0.5 KW = 500 W -> same 2.4 h.
      final estimate = estimateBatteryBackup(
        batteryCount: 1,
        batteryCapacityAh: prefixedValue(100000, 1),
        batteryVoltage: prefixedValue(12000, 1),
        loadWatts: prefixedValue(0.5, 5),
        wiring: BatteryWiring.single,
      );

      expect(estimate.hours, closeTo(2.4, 0.0001));
      expect(prefixedValue(2, 0), 2);
      expect(prefixedValue(2, 99), 2 * 1e9);
    });

    test('lengths convert to feet with the original factors', () {
      expect(lengthToFeet(1, 0), 1);
      expect(lengthToFeet(1, 1), closeTo(3.28084, 0.0001));
      expect(lengthToFeet(12, 5), closeTo(1, 0.0001));
    });
  });

  group('engineering estimates', () {
    test('calculates AC tonnage from room volume and occupancy', () {
      expect(
        requiredAcTons(lengthFeet: 12, widthFeet: 10, heightFeet: 8, people: 3),
        closeTo(1.11, 0.0001),
      );
    });

    test('calculates hydraulic pump power', () {
      expect(
        waterPumpPower(
          flowGallonsPerMinute: 100,
          headFeet: 50,
          outputUnit: PumpPowerUnit.horsepower,
        ),
        closeTo(1.2626, 0.0001),
      );
    });

    test('sizes a solar plant with the original six-input model', () {
      final estimate = estimateSolarPlant(
        totalLoadWatts: 1000,
        batteryVoltage: 12,
        batteryCapacityAh: 100,
        requiredBackupHours: 5,
        panelWatt: 375,
        connectedLoad: 500,
      );

      // Inverter = load + 25%.
      expect(estimate.inverterWatts, closeTo(1250, 0.0001));
      // Single-battery backup = Ah x V / load.
      expect(estimate.backupHoursSingleBattery, closeTo(1.2, 0.0001));
      // Charging current = Ah / 10.
      expect(estimate.chargingCurrentAmps, closeTo(10, 0.0001));
      // Batteries needed = required backup / single-battery backup.
      expect(estimate.batteryCount, closeTo(5 / 1.2, 0.0001));
      // Solar wattage = V x charging current x batteries; panels = /375.
      expect(estimate.solarWattage, closeTo(500, 0.0001));
      expect(estimate.panelCount, closeTo(500 / 375, 0.0001));
      // With connected load added.
      expect(estimate.solarWattageWithConnectedLoad, closeTo(1000, 0.0001));
      expect(estimate.panelCountWithConnectedLoad, closeTo(1000 / 375, 0.0001));
    });

    test('solar plant survives a zero load and an unusable panel rating', () {
      final zeroLoad = estimateSolarPlant(
        totalLoadWatts: 0,
        batteryVoltage: 12,
        batteryCapacityAh: 100,
        requiredBackupHours: 5,
        panelWatt: 375,
        connectedLoad: 500,
      );
      expect(zeroLoad.backupHoursSingleBattery, 0);
      expect(zeroLoad.batteryCount, 0);

      final badPanel = estimateSolarPlant(
        totalLoadWatts: 1000,
        batteryVoltage: 12,
        batteryCapacityAh: 100,
        requiredBackupHours: 5,
        panelWatt: double.infinity,
        connectedLoad: 500,
      );
      expect(badPanel.panelCount, 0);
      expect(badPanel.panelCountWithConnectedLoad, 0);
    });
  });
}
