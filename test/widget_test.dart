import 'package:flutter_test/flutter_test.dart';
import 'package:mpesa_analyzer/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MpesaAnalyzerApp());

    // Verify that the title is present (or any other basic smoke test element)
    expect(find.text('M-Pesa Flow'), findsOneWidget);
  });
}
