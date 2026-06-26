import 'package:flutter_test/flutter_test.dart';
import 'package:farma_home/main.dart';

void main() {
  testWidgets('App starts', (WidgetTester tester) async {
    await tester.pumpWidget(const FarmaHomeApp());
    expect(find.text('FarmaHome'), findsOneWidget);
  });
}
