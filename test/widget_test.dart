import 'package:flutter_test/flutter_test.dart';

import 'package:brick_breaker/src/widgets/game_app.dart';

void main() {
  testWidgets('GameApp builds without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const GameApp());
    expect(find.byType(GameApp), findsOneWidget);
  });
}