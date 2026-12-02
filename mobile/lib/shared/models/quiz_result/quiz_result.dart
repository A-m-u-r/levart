import 'package:equatable/equatable.dart';
import 'package:json_annotation/json_annotation.dart';

part 'quiz_result.g.dart';

@JsonSerializable()
class QuizResult extends Equatable {
  final int? id;
  @JsonKey(name: 'num_days')
  final int numDays;

  @JsonKey(name: 'city_id')
  final int cityId;

  final Map<String, int> interests;
  final List<QuestionResult> questions;

  const QuizResult({
    this.id,
    required this.numDays,
    required this.interests,
    required this.questions,
    required this.cityId,
  });

  factory QuizResult.fromJson(Map<String, dynamic> json) =>
      _$QuizResultFromJson(json);

  Map<String, dynamic> toJson() => _$QuizResultToJson(this);

  QuizResult copyWith(
      {int? numDays,
      Map<String, int>? interests,
      List<QuestionResult>? questions,
      int? cityId,
      int? id}) {
    return QuizResult(
        cityId: cityId ?? this.cityId,
        numDays: numDays ?? this.numDays,
        interests: interests ?? this.interests,
        questions: questions ?? this.questions,
        id: id ?? this.id);
  }

  @override
  List<Object?> get props => [numDays, interests, questions, cityId];
}

@JsonSerializable()
class QuestionResult extends Equatable {
  @JsonKey(name: 'question_id')
  final int questionId;
  @JsonKey(name: 'answer_id')
  final int answerId;
  @JsonKey(name: 'question_type')
  final String questionType;

  const QuestionResult({
    required this.questionId,
    required this.answerId,
    required this.questionType,
  });

  factory QuestionResult.fromJson(Map<String, dynamic> json) =>
      _$QuestionResultFromJson(json);

  Map<String, dynamic> toJson() => _$QuestionResultToJson(this);

  @override
  List<Object?> get props => [questionId, answerId, questionType];
}
