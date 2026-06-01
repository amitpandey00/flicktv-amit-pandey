import 'package:flutter_test/flutter_test.dart';

import 'package:flicktv_amit_pandey/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FlickTVApp());
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('blinkit'), findsOneWidget);
  });
}
