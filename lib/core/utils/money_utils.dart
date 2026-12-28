abstract final class MoneyUtils {
  static const int minorUnitFactor = 100;

  // Maximum supported transaction: 999,999,999.99
  static const int maxAmountMinor = 99999999999;

  static int? tryParseToMinorUnits(String input) {
    final value = input.trim();

    final pattern = RegExp(r'^\d{1,9}(\.\d{1,2})?$');

    if (!pattern.hasMatch(value)) {
      return null;
    }

    final parts = value.split('.');

    final wholePart = int.parse(parts[0]);

    final decimalPart = parts.length == 2
        ? int.parse(parts[1].padRight(2, '0'))
        : 0;

    final amountMinor = (wholePart * minorUnitFactor) + decimalPart;

    if (!isValidAmount(amountMinor)) {
      return null;
    }

    return amountMinor;
  }

  static double toMajorUnits(int amountMinor) {
    return amountMinor / minorUnitFactor;
  }

  static bool isValidAmount(int amountMinor) {
    return amountMinor > 0 && amountMinor <= maxAmountMinor;
  }

  static String toEditableAmount(int amountMinor) {
    final absolute = amountMinor.abs();

    final wholePart = absolute ~/ minorUnitFactor;

    final decimalPart = absolute % minorUnitFactor;

    final sign = amountMinor < 0 ? '-' : '';

    return '$sign$wholePart.'
        '${decimalPart.toString().padLeft(2, '0')}';
  }
}
