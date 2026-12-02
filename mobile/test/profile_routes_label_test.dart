import 'package:first/features/profile/ui/widgets/buttons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('profile describes the personal routes screen accurately', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Column(children: [Buttons()]))));
    expect(find.text('Мои маршруты'), findsOneWidget);
    expect(find.text('Пройденные маршруты'), findsNothing);
  });
}
