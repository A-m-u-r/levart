import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

import 'interest.dart';
import 'question_of_quiz.dart';

part 'quiz.g.dart';

@JsonSerializable()
class Quiz extends Equatable {
  final int id;
  final String name;

  final List<QuestionOfQuiz> questions;
  final List<Interest> interests;

  const Quiz({required this.questions, required this.id, required this.name, required this.interests});

  factory Quiz.fromJson(Map<String, dynamic> json) => _$QuizFromJson(json);

  Map<String, dynamic> toJson() => _$QuizToJson(this);

  static List<Quiz> parseList(List<dynamic> json) =>
      json.map((e) => Quiz.fromJson(e)).toList();

  @override
  List<Object?> get props => [];
}
