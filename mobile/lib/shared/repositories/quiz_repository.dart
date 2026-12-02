import 'package:first/shared/models/quiz/quiz.dart';

import 'abstract_repository.dart';

class QuizRepository extends AbstractRepository {
  QuizRepository();

  Future<List<Quiz>> getQuizzes(int cityId) async {
    final response = await dio.get('/quizzes/$cityId');
    final data = Quiz.parseList(response.data);
    return data;
  }

  Future<Quiz> getQuiz(int id) async {
    final response = await dio.get('/quizzes/$id');
    return Quiz.fromJson(response.data);
  }
}
