import 'package:flutter_test/flutter_test.dart';

import 'package:picknship/utils/currency.dart';

void main() {
  group('formatEgp', () {
    test('formats a whole amount with the EGP prefix', () {
      final text = formatEgp(80);
      expect(text, contains('EGP'));
      expect(text, contains('80'));
      expect(text, isNot(contains('.')));
    });

    test('shows decimals when asked', () {
      final text = formatEgp(48.5, decimalDigits: 2);
      expect(text, contains('48.50'));
    });

    test('groups thousands', () {
      expect(formatEgp(2380), contains('2,380'));
    });
  });
}
