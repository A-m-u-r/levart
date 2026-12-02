import '../models/models.dart';
import 'abstract_repository.dart';

class ReadyRouteRepository extends AbstractRepository {
  ReadyRouteRepository();

  Future<List<PreviewReadyRoute>> getReadyRoutes() async {
    final response = await dio.get('/route-templates');
    final cities = response.data as List;
    return [
      for (final city in cities.cast<Map<String, dynamic>>())
        for (final template
            in (city['templates'] as List).cast<Map<String, dynamic>>())
          PreviewReadyRoute.fromApi(city, template),
    ];
  }

  Future<RouteModel> createReadyRoute(PreviewReadyRoute template) async {
    final response = await dio
        .post('/route-templates/${template.cityId}/${template.id}');
    return RouteModel.fromJson(response.data as Map<String, dynamic>);
  }
}
