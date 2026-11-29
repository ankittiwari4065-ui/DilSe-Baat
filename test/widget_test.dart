import 'package:dilse_baat/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('DilSe Baat demo login renders', (WidgetTester tester) async {
    await tester.pumpWidget(const DilSeBaatApp());
    expect(find.text('DilSe Baat'), findsOneWidget);
    expect(find.text('Send Demo OTP'), findsOneWidget);
  });
}
