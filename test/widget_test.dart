import 'package:flutter_test/flutter_test.dart';
import 'package:expenwise/app.dart';

void main() {
  testWidgets('Expenwise displays the starter screen', (
      tester,
      ) async {
    await tester.pumpWidget(const ExpenwiseApp());

    expect(find.text('Expenwise'), findsOneWidget);
  });
}