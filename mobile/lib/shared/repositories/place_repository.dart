import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/abstract_repository.dart';

class PlaceRepository extends AbstractRepository {
  Future<PlaceFull> getOne(int placeId) async {
    final response = await dio.get('/places/$placeId');
    return PlaceFull.fromJson(response.data);
  }

  Future<RouteModel> replacePlace(
      RouteModel route, int dayNumber, int placeId) async {
    final placesToReplace = <String, List<int>>{
      for (final day in route.oneDayRoutes)
        '${day.day}': day.day == dayNumber ? [placeId] : [],
    };
    final request = {
      'route': route.toJson(),
      'places_to_replace': placesToReplace
    };
    final suggestions = await dio.post('/routes/edit', data: request);
    final days = suggestions.data['one_day_routes'] as List;
    final editedDay = days.cast<Map<String, dynamic>>().firstWhere(
          (day) => day['day'] == dayNumber,
        );
    final suggestionGroups = editedDay['sugs'] as List;
    if (suggestionGroups.isEmpty) {
      throw StateError('Для этого места пока нет замены');
    }
    final options = (suggestionGroups.first as List)
        .map((item) => PlaceBrief.fromJson(item as Map<String, dynamic>));
    final alternatives = options.where((item) => item.id != placeId);
    if (alternatives.isEmpty) {
      throw StateError('Для этого места пока нет замены');
    }
    final newPlaces = <String, List<int>>{
      for (final day in route.oneDayRoutes)
        '${day.day}': day.day == dayNumber ? [alternatives.first.id] : [],
    };
    final response = await dio.patch('/routes/update', data: {
      ...request,
      'new_places': newPlaces,
    });
    return RouteModel.fromJson(response.data as Map<String, dynamic>);
  }
}
