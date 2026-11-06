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
  });
}
