import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'answer_of_quiz.g.dart';

@JsonSerializable()
class AnswerOfQuiz extends Equatable {
  final int? id;
  final String? text;


  const AnswerOfQuiz({required this.id, required this.text});

  factory AnswerOfQuiz.fromJson(Map<String, dynamic> json) =>
      _$AnswerOfQuizFromJson(json);

  Map<String, dynamic> toJson() => _$AnswerOfQuizToJson(this);

  static List<AnswerOfQuiz> parseList(List<dynamic> json) =>
      json.map((e) => AnswerOfQuiz.fromJson(e)).toList();

  @override
  List<Object?> get props => [id, text];
}
