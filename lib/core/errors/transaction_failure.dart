class TransactionFailure implements Exception {
  final String message;
  final String? code;

  const TransactionFailure(this.message, {this.code});

  @override
  String toString() => message;
}
