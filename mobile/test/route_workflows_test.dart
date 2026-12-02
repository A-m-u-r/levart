import 'dart:convert';

import 'package:dio/dio.dart';
import 'package:first/features/detail_route/bloc/bloc.dart';
import 'package:first/features/detail_route/ui/detail_route_view.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/place_repository.dart';
import 'package:first/shared/repositories/route_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

Map<String, dynamic> place(int id) => {
      'place_id': id,
      'place_name': 'Место $id',
      'latitude': 55.75,
      'longitude': 37.61,
      'rating': null,
      'description': 'Описание',
      'images': null,
    };

Map<String, dynamic> routeJson(int placeId) => {
      'id': 42,
      'user_id': 3,
      'city_id': 1,
      'city_name': 'Москва',
      'one_day_routes': [
        {
          'id': 99,
          'day': 1,
          'places': [place(placeId)]
        }
      ],
    };

void main() {
  late Dio dio;
  late List<RequestOptions> requests;

  setUp(() {
    requests = [];
    dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      requests.add(request);
      dynamic result;
      if (request.path == '/routes/edit') {
        result = {
          ...routeJson(7),
          'one_day_routes': [
            {
              'id': 99,
              'day': 1,
              'places': [],
              'sugs': [
                [place(7), place(8)]
              ]
            }
          ],
        };
      } else if (request.path == '/routes/update') {
        // The old request shape gets its old expected response so that the
        // assertion can explain which protocol was used.
        result = (request.data as Map).containsKey('place_to_replace')
            ? {'new_place': place(8)}
            : routeJson(8);
      } else {
        throw StateError('Unexpected request: ${request.path}');
      }
      handler.resolve(
          Response(requestOptions: request, data: result, statusCode: 200));
    }));
    GetIt.I.registerSingleton<Dio>(dio);
    GetIt.I.registerSingleton<RouteRepository>(RouteRepository());
    GetIt.I.registerSingleton<PlaceRepository>(PlaceRepository());
  });

  tearDown(() async => GetIt.I.reset());

  test('replace place uses suggestions then saves actual selected replacement',
      () async {
    final bloc = RouteBloc();
    bloc.add(RouteSuccessEvent(route: RouteModel.fromJson(routeJson(7))));
    await bloc.stream.firstWhere((s) => s.status == RequestStatus.success);
    bloc.add(const RouteUpdateLocationEvent(
        locationId: 7, dayIndex: 0, placeIndex: 0));
    final result = await bloc.stream
        .firstWhere((s) =>
            s.loadingPlaceId == -1 &&
            s.route!.oneDayRoutes[0].places[0].id == 8)
        .timeout(const Duration(seconds: 2));
    expect(result.route!.oneDayRoutes[0].places[0].id, 8);
    expect(requests.map((r) => '${r.method} ${r.path}').toList(),
        ['POST /routes/edit', 'PATCH /routes/update']);
    final body =
        jsonDecode(jsonEncode(requests.last.data)) as Map<String, dynamic>;
    expect(body['places_to_replace']['1'], [7]);
    expect(body['new_places']['1'], [8]);
    await bloc.close();
  });

  test('replacement failure keeps the route and clears its loading indicator',
      () async {
    dio.interceptors.clear();
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      handler.reject(DioException(
          requestOptions: request, type: DioExceptionType.connectionError));
    }));
    final bloc = RouteBloc();
    bloc.add(RouteSuccessEvent(route: RouteModel.fromJson(routeJson(7))));
    await bloc.stream.firstWhere((s) => s.status == RequestStatus.success);
    bloc.add(const RouteUpdateLocationEvent(
        locationId: 7, dayIndex: 0, placeIndex: 0));
    final result = await bloc.stream
        .firstWhere((s) => s.editError != null)
        .timeout(const Duration(seconds: 2));
    expect(result.loadingPlaceId, -1);
    expect(result.route!.oneDayRoutes[0].places[0].id, 7);
    expect(result.editError, contains('Не удалось заменить место'));
    await bloc.close();
  });

  testWidgets('route displays a button to open its map', (tester) async {
    final bloc = RouteBloc();
    await tester.pumpWidget(MaterialApp(
        home: BlocProvider.value(value: bloc, child: const DetailRouteView())));
    bloc.add(RouteSuccessEvent(route: RouteModel.fromJson(routeJson(7))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Смотреть на карте'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.runAsync(() => bloc.close());
  });
}
