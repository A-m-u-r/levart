import 'package:first/shared/models/city/city.dart';

import 'abstract_repository.dart';

class CityRepository extends AbstractRepository {
  Future<List<City>> getMany([int? countryId]) async {
    final response = await dio.get('/cities');
    final data = City.parseList(response.data);
    return data;
  }

  Future<City> getOne(int id) async {
    try {
      final response = await dio.get('/cities/$id');
      final data = City.fromJson(response.data);
      return data;
    } catch (ex) {
      throw Error();
    }
  }
}
