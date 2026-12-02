import 'dart:async';

import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/abstract_repository.dart';

class RouteRepository extends AbstractRepository {
  RouteRepository();

  Future<RouteModel> createRoute(QuizResult result) async {
    final response = await dio.post('/quizzes/answers', data: result.toJson());
    return RouteModel.fromJson(response.data);
  }

  Future<RouteModel> getRoute(int routeId) async {
    final response = await dio.get('/routes/$routeId');
    return RouteModel.fromJson(response.data);
  }

  Future<List<ShortRoute>> getMyRoutes() async {
    final response = await dio.get('/routes');
    return ShortRoute.toList(response.data);
  }
}
