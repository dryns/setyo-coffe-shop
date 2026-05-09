import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:setyo_coffee_shop/main.dart';

void main() {
  testWidgets('menampilkan judul home page', (WidgetTester tester) async {
    SharedPreferences.setMockInitialValues({});
    await tester.pumpWidget(const SetyoCoffeeApp());
    await tester.pump(const Duration(seconds: 2));
    await tester.pumpAndSettle();

    expect(find.text('Setyo Coffee Shop'), findsWidgets);
  });
}
