part of 'quiz_result_bloc.dart';

abstract class QuizResultEvent extends Equatable {
  const QuizResultEvent();
}

class QuizResultNumDaysEvent extends QuizResultEvent {
  final int numDays;

  const QuizResultNumDaysEvent(this.numDays);

  @override
  List<Object?> get props => [numDays];
}

class QuizResultInitEvent extends QuizResultEvent {
  final List<Interest> interests;
  final int quizId;

  const QuizResultInitEvent({
    required this.interests,
    required this.quizId,
  });

  @override
  List<Object?> get props => [interests, quizId];
}

class QuizResultAnswersEvent extends QuizResultEvent {
  final QuestionResult questionResult;

  const QuizResultAnswersEvent(this.questionResult);

  @override
  List<Object?> get props => [questionResult];
}

class QuizResultInterestEvent extends QuizResultEvent {
  final MapEntry<String, int> entry;

  const QuizResultInterestEvent(this.entry);

  @override
  List<Object?> get props => [entry];
}
