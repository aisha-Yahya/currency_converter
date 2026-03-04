import 'package:flutter_test/flutter_test.dart';

import 'package:currency_converter/main.dart';

void main() {
  testWidgets('App renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartCurrencyConverterApp());

    expect(find.text('Smart Currency'), findsOneWidget);
    expect(find.text('Converter'), findsOneWidget);
  });
}
