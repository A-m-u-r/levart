part of 'quiz_result_bloc.dart';

abstract class QuizResultState extends Equatable {
  final QuizResult result;

  const QuizResultState(this.result);
}

class QuizResultInitial extends QuizResultState {
  const QuizResultInitial(super.result);

  @override
  List<Object> get props => [result];
}

class QuizResultChange extends QuizResultState {
  const QuizResultChange(super.result);

  @override
  List<Object?> get props => [result];
}
