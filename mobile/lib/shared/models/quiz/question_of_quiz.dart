import 'package:equatable/equatable.dart';
import 'package:first/shared/models/quiz/answer_of_quiz.dart';
import 'package:json_annotation/json_annotation.dart';

part 'question_of_quiz.g.dart';

enum QuestionType { singleAnswer, slider }

@JsonSerializable()
class QuestionOfQuiz extends Equatable {
  final int id;
  final String question;
  @JsonKey(name: 'type')
  final String questionType;
  final List<AnswerOfQuiz> answer;


  const QuestionOfQuiz({
    required this.id,
    required this.question,
    required this.questionType,
    required this.answer,
  });

  factory QuestionOfQuiz.fromJson(Map<String, dynamic> json) =>
      _$QuestionOfQuizFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionOfQuizToJson(this);

  static List<QuestionOfQuiz> parseList(List<dynamic> json) =>
      json.map((e) => QuestionOfQuiz.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, question, answer];
}
