import 'package:flutter_test/flutter_test.dart';
import 'package:gymlight/app.dart';

void main() {
  testWidgets('app inicia sem crash', (WidgetTester tester) async {
    await tester.pumpWidget(const App());
    expect(find.text('GymLight'), findsWidgets);
  });
}