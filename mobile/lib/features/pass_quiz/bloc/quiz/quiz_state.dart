part of 'quiz_bloc.dart';

abstract class QuizState extends Equatable {
  const QuizState();
}

class QuizInitial extends QuizState {
  @override
  List<Object> get props => [];
}

class QuizLoadingState extends QuizState {
  @override
  List<Object?> get props => [];
}

class QuizSuccessState extends QuizState {
  final Quiz quiz;

  const QuizSuccessState({required this.quiz});

  @override
  List<Object?> get props => [];
}

class QuizFailureState extends QuizState {
  final String message;

  const QuizFailureState(
    this.message,
  );

  @override
  List<Object?> get props => [message];
}
