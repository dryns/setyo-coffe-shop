import 'package:flutter_test/flutter_test.dart';
import 'package:setyo_coffee_shop/main.dart';

void main() {
  testWidgets('menampilkan judul aplikasi', (WidgetTester tester) async {
    await tester.pumpWidget(const SetyoCoffeeApp());
    await tester.pump();

    expect(find.text('Setyo Coffee Shop'), findsOneWidget);
  });
}
