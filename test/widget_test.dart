import 'package:flutter_test/flutter_test.dart';
import 'package:fishing_pro/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const FishingProApp());
    expect(find.text('스마트 조업 도우미'), findsOneWidget);
  });
}
