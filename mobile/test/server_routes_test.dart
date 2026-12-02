import 'package:first/shared/models/route/short_route.dart';
import 'package:first/shared/models/route/route.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('personal route list accepts the server response without invented fields', () {
    final route = ShortRoute.fromJson({'id': 42, 'city_name': 'Москва'});
    expect(route.id, 42);
    expect(route.cityName, 'Москва');
    expect(route.createdAt, isNull);
  });

  test('route details accept the server response without a date', () {
    final route = RouteModel.fromJson({
      'id': 42, 'user_id': 2, 'city_id': 1,
      'city_name': 'Москва', 'one_day_routes': <Object>[],
    });
    expect(route.id, 42);
    expect(route.createdAt, isNull);
  });
}
