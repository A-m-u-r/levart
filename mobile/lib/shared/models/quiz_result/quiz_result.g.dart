// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'quiz_result.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuizResult _$QuizResultFromJson(Map<String, dynamic> json) => QuizResult(
      id: json['id'] as int?,
      numDays: json['num_days'] as int,
      interests: Map<String, int>.from(json['interests'] as Map),
      questions: (json['questions'] as List<dynamic>)
          .map((e) => QuestionResult.fromJson(e as Map<String, dynamic>))
          .toList(),
      cityId: json['city_id'] as int,
    );

Map<String, dynamic> _$QuizResultToJson(QuizResult instance) =>
    <String, dynamic>{
      'id': instance.id,
      'num_days': instance.numDays,
      'city_id': instance.cityId,
      'interests': instance.interests,
      'questions': instance.questions,
    };

QuestionResult _$QuestionResultFromJson(Map<String, dynamic> json) =>
    QuestionResult(
      questionId: json['question_id'] as int,
      answerId: json['answer_id'] as int,
      questionType: json['question_type'] as String,
    );

Map<String, dynamic> _$QuestionResultToJson(QuestionResult instance) =>
    <String, dynamic>{
      'question_id': instance.questionId,
      'answer_id': instance.answerId,
      'question_type': instance.questionType,
    };
