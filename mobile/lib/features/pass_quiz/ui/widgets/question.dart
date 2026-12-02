import 'dart:math';

import 'package:first/features/pass_quiz/bloc/bloc.dart';
import 'package:first/features/pass_quiz/ui/widgets/num_days.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/models/quiz/question_of_quiz.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Question extends StatelessWidget {
  final QuestionOfQuiz question;
  final Function() onClick;

  const Question({super.key, required this.question, required this.onClick});

  @override
  Widget build(BuildContext context) {
    if (question.questionType == 'single_to_input') {
      return NumDays(
        onClick: onClick,
        title: question.question,
      );
    } else if (question.questionType == 'single_to_choose') {
      return buildChoise(context);
    }

    return const Text('fail');
  }

  Widget buildChoise(BuildContext context) {
    final answers = question.answer;
    final random = Random().nextInt(bgGradients.length - 1);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(bgGradients[random]), fit: BoxFit.fill)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            question.question,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
          Container(
            padding: const EdgeInsets.only(bottom: 40),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: answers
                  .map(
                    (e) => Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: RoundedButton(
                        onPressed: () {
                          BlocProvider.of<QuizResultBloc>(context).add(
                            QuizResultAnswersEvent(
                              QuestionResult(
                                  questionId: question.id,
                                  answerId: e.id!,
                                  questionType: question.questionType),
                            ),
                          );
                          onClick();
                        },
                        child: Text(e.text ?? '-'),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }
}
