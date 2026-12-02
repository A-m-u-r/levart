part of 'quiz_bloc.dart';

abstract class QuizEvent extends Equatable {
  const QuizEvent();
}

class QuizLoadingEvent extends QuizEvent {
  final int cityId;

  const QuizLoadingEvent({required this.cityId});

  @override
  List<Object?> get props => [];
}
