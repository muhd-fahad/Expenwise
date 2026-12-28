class CategoryFailure implements Exception {
  final String message;
  final String? code;

  const CategoryFailure(this.message, {this.code});

  @override
  String toString() => message;
}
