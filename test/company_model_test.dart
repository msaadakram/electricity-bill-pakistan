import 'package:billchecker/data/company_data.dart';
import 'package:billchecker/models/company.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('company routing', () {
    test('Pakistan companies open the utility duplicate-bill flow', () {
      expect(pakistanCompanies, isNotEmpty);
      for (final company in pakistanCompanies) {
        expect(company.isPakistan, isTrue);
        expect(company.isOverseas, isFalse);
        expect(company.usesBillInquiryApi, isFalse, reason: company.name);
      }
    });

    test('overseas water and internet companies open the payment page', () {
      expect(overseasCompanies, isNotEmpty);
      for (final company in overseasCompanies) {
        expect(company.isOverseas, isTrue);
        expect(company.usesBillInquiryApi, isFalse, reason: company.name);
      }
    });

    test('only overseas electricity companies use the inquiry API', () {
      expect(overseasBillCompanies, isNotEmpty);
      for (final company in overseasBillCompanies) {
        expect(company.isOverseas, isTrue);
        expect(company.usesBillInquiryApi, isTrue, reason: company.name);
      }
    });

    test('company IDs are unique inside each group', () {
      for (final entry in {
        'Pakistan': pakistanCompanies,
        'Overseas': overseasCompanies,
        'Overseas bill': overseasBillCompanies,
      }.entries) {
        final ids = entry.value.map((company) => company.id).toList();
        expect(
          ids.toSet(),
          hasLength(ids.length),
          reason: '${entry.key} has a duplicate company ID',
        );
      }
    });

    test('history keys are unique across all companies', () {
      final keys = [
        ...pakistanCompanies,
        ...overseasCompanies,
        ...overseasBillCompanies,
      ].map((company) => company.historyKey).toList();

      expect(keys.toSet(), hasLength(keys.length));
    });

    test('the local and overseas K-Electric keep separate history', () {
      final local = pakistanCompanies.firstWhere(
        (company) => company.id == 'KESC0001',
      );
      final overseas = overseasBillCompanies.firstWhere(
        (company) => company.id == 'KESC0001',
      );

      expect(local.historyKey, isNot(overseas.historyKey));
    });

    test('routing is derived from the company group', () {
      const pakistan = Company(
        id: 'X',
        name: 'X',
        area: 'X',
        logoAsset: 'X',
        billCode: 'X',
      );
      const water = Company(
        id: 'Y',
        name: 'Y',
        area: 'Y',
        logoAsset: 'Y',
        billCode: 'Y',
        group: CompanyGroup.overseas,
      );
      const electricityAbroad = Company(
        id: 'Z',
        name: 'Z',
        area: 'Z',
        logoAsset: 'Z',
        billCode: 'Z',
        group: CompanyGroup.overseasBill,
      );

      expect(pakistan.isPakistan, isTrue);
      expect(pakistan.usesBillInquiryApi, isFalse);
      expect(water.isOverseas, isTrue);
      expect(water.usesBillInquiryApi, isFalse);
      expect(electricityAbroad.isOverseas, isTrue);
      expect(electricityAbroad.usesBillInquiryApi, isTrue);
    });
  });
}
