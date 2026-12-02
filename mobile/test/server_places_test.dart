import 'package:first/shared/models/place/place_brief_model.dart';
import 'package:first/shared/models/place/place_full_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final serverPlace = <String, dynamic>{
    'place_id': 3, 'place_name': 'Красная площадь',
    'latitude': 55.7539, 'longitude': 37.6208,
    'rating': null, 'description': 'Площадь', 'images': <String>[],
    'province': 'Москва', 'locality': 'Москва', 'street': null, 'house': null,
    'comments': <Object>[],
  };
  test('route place decodes actual server fields and preserves them in requests', () {
    final place = PlaceBrief.fromJson(serverPlace);
    expect(place.id, 3);
    expect(place.name, 'Красная площадь');
    expect(place.toJson()['place_id'], 3);
    expect(place.toJson()['place_name'], 'Красная площадь');
  });
  test('place details decode actual server fields', () {
    final place = PlaceFull.fromJson(serverPlace);
    expect(place.id, 3);
    expect(place.name, 'Красная площадь');
    expect(place.district, 'Москва');
  });
}
