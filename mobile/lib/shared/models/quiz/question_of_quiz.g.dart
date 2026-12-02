// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'question_of_quiz.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

QuestionOfQuiz _$QuestionOfQuizFromJson(Map<String, dynamic> json) =>
    QuestionOfQuiz(
      id: json['id'] as int,
      question: json['question'] as String,
      questionType: json['type'] as String,
      answer: (json['answer'] as List<dynamic>)
          .map((e) => AnswerOfQuiz.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

Map<String, dynamic> _$QuestionOfQuizToJson(QuestionOfQuiz instance) =>
    <String, dynamic>{
      'id': instance.id,
      'question': instance.question,
      'type': instance.questionType,
      'answer': instance.answer,
    };
