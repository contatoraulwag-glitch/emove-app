import 'package:flutter_test/flutter_test.dart';

import 'package:emove_novo/main.dart';

void main() {
  testWidgets('eMove app boots with the real application root', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const EmoveApp());
    await tester.pump(const Duration(seconds: 2));

    expect(find.byType(EmoveApp), findsOneWidget);
  });
}
