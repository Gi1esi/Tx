import 'package:flutter_test/flutter_test.dart';
import 'package:transactly/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const TransactlyApp());
    expect(find.text('Transactly — setting up...'), findsOneWidget);
  });
}