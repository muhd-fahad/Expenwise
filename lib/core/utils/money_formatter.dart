import 'package:intl/intl.dart';

import 'money_utils.dart';

abstract final class MoneyFormatter {
  static String format(
    int amountMinor, {
    required String currencyCode,
    String? locale,
  }) {
    final formatter = NumberFormat.simpleCurrency(
      name: currencyCode,
      locale: locale,
      decimalDigits: 2,
    );

    return formatter.format(MoneyUtils.toMajorUnits(amountMinor));
  }
}
