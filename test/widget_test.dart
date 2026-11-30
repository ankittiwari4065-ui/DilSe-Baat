import 'package:flutter_test/flutter_test.dart';
import 'package:dilse_baat/main.dart';

void main() {
testWidgets('DilSe Baat app renders', (WidgetTester tester) async {
await tester.pumpWidget(const DilSeBaat());

expect(find.text('DilSe Baat'), findsOneWidget);

});
}
