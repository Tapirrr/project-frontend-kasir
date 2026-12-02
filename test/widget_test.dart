import 'package:flutter_test/flutter_test.dart';
import 'package:frontend/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const KasirUmkmApp());
    expect(find.byType(KasirUmkmApp), findsOneWidget);
  });
}
