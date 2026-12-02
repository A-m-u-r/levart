import 'package:first/features/ready_routes/ui/widgets/header.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ready-route heading explains source and availability', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: Scaffold(body: Header())));
    expect(find.text('Данные из открытых источников; доступность и часы работы проверяйте перед посещением.'), findsOneWidget);
  });
}
