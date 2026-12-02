import 'package:equatable/equatable.dart';
import 'package:first/shared/models/quiz/interest.dart';
import 'package:first/shared/models/quiz_result/quiz_result.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'quiz_result_event.dart';

part 'quiz_result_state.dart';

class QuizResultBloc extends Bloc<QuizResultEvent, QuizResultState> {
  final int cityId;

  QuizResultBloc({required this.cityId})
      : super(QuizResultInitial(QuizResult(
          numDays: 0,
          interests: const {},
          questions: const [],
          cityId: cityId,
        ))) {
    on<QuizResultNumDaysEvent>((event, emit) {
      final copy = state.result.copyWith(numDays: event.numDays);
      emit(QuizResultChange(copy));
    });

    on<QuizResultAnswersEvent>((event, emit) {
      final list = List.of(state.result.questions);
      list.add(event.questionResult);
      final copy = state.result.copyWith(questions: list);
      emit(QuizResultChange(copy));
    });

    on<QuizResultInterestEvent>((event, emit) {
      final map = Map<String, int>.from(state.result.interests);
      map[event.entry.key] = event.entry.value.toInt();
      final copy = state.result.copyWith(interests: map);
      emit(QuizResultChange(copy));
    });

    on<QuizResultInitEvent>((event, emit) {
      final map = <String, int>{};
      for (var element in event.interests) {
        map[element.name] = 0;
      }
      final copy = state.result.copyWith(
        interests: map,
        id: event.quizId,
      );
      emit(QuizResultChange(copy));
    });
  }
}
