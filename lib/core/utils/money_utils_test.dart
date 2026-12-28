import 'package:flutter_test/flutter_test.dart';

import 'package:expenwise/core/utils/money_utils.dart';

void main() {
  group('MoneyUtils', () {
    test('converts whole amount into minor units', () {
      expect(MoneyUtils.tryParseToMinorUnits('450'), 45000);
    });

    test('converts one decimal place correctly', () {
      expect(MoneyUtils.tryParseToMinorUnits('450.5'), 45050);
    });

    test('converts two decimal places correctly', () {
      expect(MoneyUtils.tryParseToMinorUnits('450.75'), 45075);
    });

    test('supports smallest positive amount', () {
      expect(MoneyUtils.tryParseToMinorUnits('0.01'), 1);
    });

    test('rejects negative amounts', () {
      expect(MoneyUtils.tryParseToMinorUnits('-100'), isNull);
    });

    test('rejects zero amounts', () {
      expect(MoneyUtils.tryParseToMinorUnits('0'), isNull);
    });

    test('rejects excessive decimal places', () {
      expect(MoneyUtils.tryParseToMinorUnits('10.999'), isNull);
    });

    test('rejects invalid text', () {
      expect(MoneyUtils.tryParseToMinorUnits('abc'), isNull);
    });

    test('rejects amounts above the limit', () {
      expect(MoneyUtils.tryParseToMinorUnits('1000000000'), isNull);
    });

    test('converts minor units to major units', () {
      expect(MoneyUtils.toMajorUnits(45075), 450.75);
    });
  });
}
