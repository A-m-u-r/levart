import 'package:first/shared/widgets/gradient_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('button works in debug without analytics', (tester) async {
    var pressed = false;
    await tester.pumpWidget(MaterialApp(
      home: GradientButton(
        onPressed: () { pressed = true; },
        child: const Text('Next'),
      ),
    ));
    await tester.tap(find.text('Next'));
    await tester.pump();
    expect(pressed, isTrue);
  });
}
