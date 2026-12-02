import 'package:first/features/pass_quiz/bloc/bloc.dart';
import 'package:first/features/pass_quiz/ui/widgets/num_days.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('empty and invalid day inputs do not crash or update the number of days', (tester) async {
    final bloc = QuizResultBloc(cityId: 1);
    addTearDown(bloc.close);
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: BlocProvider.value(value: bloc, child: NumDays(title: 'Дни', onClick: () {})),
    )));
    await tester.enterText(find.byType(TextFormField), '31');
    await tester.pump();
    expect(bloc.state.result.numDays, 0);
    await tester.enterText(find.byType(TextFormField), '');
    bloc.add(const QuizResultNumDaysEvent(2));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
