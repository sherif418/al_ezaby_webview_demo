import 'package:flutter_test/flutter_test.dart';
import 'package:al_ezaby_webview_demo/app.dart';

void main() {
  testWidgets('App loads test', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    expect(find.byType(MyApp), findsOneWidget);
  });
}
