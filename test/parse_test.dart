import 'package:billchecker/utils/parse.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseFiniteDouble', () {
    test('accepts ordinary and signed decimals', () {
      expect(parseFiniteDouble('12'), 12);
      expect(parseFiniteDouble('-3.5'), -3.5);
      expect(parseFiniteDouble('0.25'), 0.25);
      expect(parseFiniteDouble('  42  '), 42);
    });

    test('rejects blank, malformed, NaN and infinite values', () {
      for (final raw in [
        '',
        '   ',
        'abc',
        'NaN',
        'Infinity',
        '-Infinity',
        '1e999',
        '-1e999',
      ]) {
        expect(parseFiniteDouble(raw), isNull, reason: 'input: "$raw"');
      }
    });
  });

  group('formatNumber', () {
    test('keeps entered decimals and trims a trailing .0', () {
      expect(formatNumber(7.5), '7.5');
      expect(formatNumber(7.25), '7.25');
      expect(formatNumber(0.25), '0.25');
      expect(formatNumber(8), '8');
      expect(formatNumber(0), '0');
    });
  });

  group('parseFiniteInt', () {
    test('accepts whole numbers and trims whitespace', () {
      expect(parseFiniteInt('0'), 0);
      expect(parseFiniteInt('7'), 7);
      expect(parseFiniteInt('-2'), -2);
      expect(parseFiniteInt(' 15 '), 15);
    });

    test('rejects fractions, NaN and overflow', () {
      for (final raw in [
        '',
        '1.5',
        '0.0001',
        'NaN',
        'Infinity',
        '1e999',
        'abc',
      ]) {
        expect(parseFiniteInt(raw), isNull, reason: 'input: "$raw"');
      }
    });
  });
}
