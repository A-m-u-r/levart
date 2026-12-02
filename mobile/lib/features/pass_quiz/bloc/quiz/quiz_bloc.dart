import 'package:equatable/equatable.dart';
import 'package:first/shared/helpers/get_response_message.dart';
import 'package:first/shared/models/quiz/quiz.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'quiz_event.dart';

part 'quiz_state.dart';

class QuizBloc extends Bloc<QuizEvent, QuizState> {
  late final QuizRepository _quizRepository;

  QuizBloc() : super(QuizInitial()) {
    _quizRepository = GetIt.I<QuizRepository>();

    on<QuizLoadingEvent>((event, emit) async {
      emit(QuizLoadingState());
      try {
        final quizzes = await _quizRepository.getQuizzes(event.cityId);
        emit(QuizSuccessState(quiz: quizzes[0]));
      } catch (ex) {
        final error = getResponseMessage(ex);
        emit(QuizFailureState(error));
      }
    });
  }
}
