class FinancialSummary {
  final int incomeMinor;
  final int expenseMinor;
  final int transactionCount;

  const FinancialSummary({
    required this.incomeMinor,
    required this.expenseMinor,
    required this.transactionCount,
  });

  const FinancialSummary.empty()
    : incomeMinor = 0,
      expenseMinor = 0,
      transactionCount = 0;

  int get balanceMinor => incomeMinor - expenseMinor;
}
