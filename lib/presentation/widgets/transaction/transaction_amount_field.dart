import 'package:material_ui/material_ui.dart';

import '../../../core/utils/money_utils.dart';

class TransactionAmountField extends StatelessWidget {
  final TextEditingController controller;
  final String currencyCode;
  final bool enabled;

  const TransactionAmountField({
    super.key,
    required this.controller,
    required this.currencyCode,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return TextFormField(
      controller: controller,
      enabled: enabled,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      textInputAction: TextInputAction.next,
      textAlign: TextAlign.center,

      style: theme.textTheme.headlineMedium?.copyWith(
        fontWeight: FontWeight.w600,
      ),

      decoration: InputDecoration(
        labelText: 'Amount ($currencyCode)',
        hintText: '0.00',
        border: const OutlineInputBorder(),
      ),

      validator: (value) {
        final amount = MoneyUtils.tryParseToMinorUnits(value ?? '');

        if (amount == null) {
          return 'Enter a valid positive amount';
        }

        return null;
      },
    );
  }
}
