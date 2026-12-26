import 'package:flutter_test/flutter_test.dart';
import 'package:ubaca/main.dart';

void main() {
  testWidgets('UbacaApp renders LoginScreen with Gmail login flow', (WidgetTester tester) async {
    await tester.pumpWidget(const UbacaApp());
    await tester.pump();

    // Verify LoginScreen title and Gmail login button
    expect(find.text('Ubaca'), findsWidgets);
    expect(find.text('Masuk dengan Gmail'), findsOneWidget);
    expect(find.text('Masuk Cepat dengan Google'), findsOneWidget);
    expect(find.text('Belum punya akun? '), findsOneWidget);
  });
}
