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

  group('solar panel count', () {
    test('rounds up a partial panel', () {
      expect(solarPanelsNeeded(totalWatts: 3800, panelWatt: 375), 11);
    });

    test('does not add a spare panel when the load divides evenly', () {
      expect(solarPanelsNeeded(totalWatts: 3750, panelWatt: 375), 10);
      expect(solarPanelsNeeded(totalWatts: 750, panelWatt: 375), 2);
    });

    test('returns zero for an empty load or an unusable panel rating', () {
      expect(solarPanelsNeeded(totalWatts: 0, panelWatt: 375), 0);
      expect(solarPanelsNeeded(totalWatts: 500, panelWatt: 0), 0);
      expect(solarPanelsNeeded(totalWatts: double.infinity, panelWatt: 375), 0);
      expect(solarPanelsNeeded(totalWatts: 1e308, panelWatt: 1e-308), 0);
    });
  });

  group('battery backup', () {
    test('a single battery ignores the battery count', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 9,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.85,
        loadWatts: 500,
        wiring: BatteryWiring.single,
      );

      expect(estimate.totalCapacityAh, 100);
      expect(estimate.totalVoltage, 12);
      expect(estimate.hours, closeTo(2.04, 0.0001));
    });

    test('series wiring multiplies voltage and keeps capacity', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 2,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.85,
        loadWatts: 500,
        wiring: BatteryWiring.series,
      );

      expect(estimate.totalCapacityAh, 100);
      expect(estimate.totalVoltage, 24);
      expect(estimate.hours, closeTo(4.08, 0.0001));
    });

    test('parallel wiring multiplies capacity and keeps voltage', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 2,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.85,
        loadWatts: 500,
        wiring: BatteryWiring.parallel,
      );

      expect(estimate.totalCapacityAh, 200);
      expect(estimate.totalVoltage, 12);
      expect(estimate.hours, closeTo(4.08, 0.0001));
    });

    test('a zero load yields zero hours instead of infinity', () {
      final estimate = estimateBatteryBackup(
        batteryCount: 1,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.85,
        loadWatts: 0,
        wiring: BatteryWiring.single,
      );

      expect(estimate.hours, 0);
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

    test('sizes solar plant from load and stored energy', () {
      final estimate = estimateSolarPlant(
        numberOfBatteries: 2,
        loadWatts: 1000,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.8,
        panelWatt: 375,
        sunHours: 5,
      );

      expect(estimate.inverterKw, closeTo(1.25, 0.0001));
      expect(estimate.backupHours, closeTo(1.92, 0.0001));
      expect(estimate.panelCount, 14);
    });

    test('solar plant panel sizing also avoids a spare panel', () {
      final estimate = estimateSolarPlant(
        numberOfBatteries: 1,
        loadWatts: 3750,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.85,
        panelWatt: 375,
        sunHours: 1,
      );

      expect(estimate.panelCount, 10);
    });

    test('solar plant honors an efficiency below ten percent', () {
      final estimate = estimateSolarPlant(
        numberOfBatteries: 1,
        loadWatts: 100,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.05,
        panelWatt: 375,
        sunHours: 5,
      );

      expect(estimate.backupHours, closeTo(0.6, 0.0001));
    });

    test('solar plant ignores an unusable panel rating', () {
      final estimate = estimateSolarPlant(
        numberOfBatteries: 1,
        loadWatts: 1000,
        batteryCapacityAh: 100,
        batteryVoltage: 12,
        efficiency: 0.8,
        panelWatt: double.infinity,
        sunHours: 5,
      );

      expect(estimate.panelCount, 0);
      expect(estimate.panelKw, 0);
    });

    test('solar plant survives a panel count that would overflow', () {
      final estimate = estimateSolarPlant(
        numberOfBatteries: 1,
        loadWatts: 1e305,
        batteryCapacityAh: 1,
        batteryVoltage: 1,
        efficiency: 0.8,
        panelWatt: 1e-300,
        sunHours: 5,
      );

      expect(estimate.panelCount, 0);
    });
  });
}
