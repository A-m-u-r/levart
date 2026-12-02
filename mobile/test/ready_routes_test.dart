import 'package:dio/dio.dart';
import 'package:first/features/ready_routes/bloc/bloc.dart';
import 'package:first/features/ready_routes/ui/widgets/list_routes.dart';
import 'package:first/features/ready_routes/ui/widgets/route_card.dart';
import 'package:first/shared/models/ready_route/preview_ready_route.dart';
import 'package:first/shared/repositories/ready_route_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

void main() {
  testWidgets('a real ready-route card shows city and place names',
      (tester) async {
    final template = PreviewReadyRoute.fromApi(
      {'city_id': 1, 'city_name': 'Москва'},
      {
        'template_id': 1,
        'name': 'Прогулка по центру',
        'ordering_note': 'Порядок примерный',
        'places': [
          {
            'place_id': 1,
            'place_name': 'Кремль',
            'latitude': 55.75,
            'longitude': 37.61,
            'rating': null,
            'description': 'Описание',
            'images': null
          }
        ]
      },
    );
    await tester.pumpWidget(
        MaterialApp(home: Scaffold(body: RouteCard(route: template))));
    expect(find.text('Москва'), findsOneWidget);
    expect(find.textContaining('Кремль'), findsOneWidget);
    expect(find.text('Добавить в мои маршруты'), findsOneWidget);
  });
  test('ready route catalogue loads real city and place names', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      expect(request.path, '/route-templates');
      handler.resolve(Response(requestOptions: request, statusCode: 200, data: [
        {
          'city_id': 1,
          'city_name': 'Москва',
          'templates': [
            {
              'template_id': 1,
              'name': 'Прогулка по центру',
              'ordering_note': 'Порядок примерный',
              'places': [
                {
                  'place_id': 1,
                  'place_name': 'Кремль',
                  'latitude': 55.75,
                  'longitude': 37.61,
                  'rating': null,
                  'description': 'Описание',
                  'images': null
                }
              ]
            }
          ]
        }
      ]));
    }));
    GetIt.I.registerSingleton<Dio>(dio);
    addTearDown(() => GetIt.I.reset());
    final routes = await ReadyRouteRepository().getReadyRoutes();
    expect(routes.length, 1);
    expect(routes.first.title, 'Прогулка по центру');
  });

  test('saving a ready route creates a personal route on the server', () async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      expect(request.method, 'POST');
      expect(request.path, '/route-templates/2/1');
      handler.resolve(Response(requestOptions: request, statusCode: 200, data: {
        'id': 42,
        'user_id': 3,
        'city_id': 2,
        'city_name': 'Санкт-Петербург',
        'one_day_routes': <Object>[],
      }));
    }));
    GetIt.I.registerSingleton<Dio>(dio);
    addTearDown(() => GetIt.I.reset());
    final template = PreviewReadyRoute.fromApi(
      {'city_id': 2, 'city_name': 'Санкт-Петербург'},
      {
        'template_id': 1,
        'name': 'Площади',
        'ordering_note': '',
        'places': <Object>[]
      },
    );
    final result = await ReadyRouteRepository().createReadyRoute(template);
    expect(result.id, 42);
    expect(result.cityName, 'Санкт-Петербург');
  });
  testWidgets('ready routes without a catalogue show an honest empty state',
      (tester) async {
    final dio = Dio(BaseOptions(baseUrl: 'http://localhost'));
    dio.interceptors.add(InterceptorsWrapper(onRequest: (request, handler) {
      handler.resolve(
          Response(requestOptions: request, statusCode: 200, data: []));
    }));
    GetIt.I.registerSingleton<Dio>(dio);
    GetIt.I.registerSingleton<ReadyRouteRepository>(ReadyRouteRepository());
    final bloc = ReadyRoutesBloc()..add(ReadyRoutesLoadingEvent());
    addTearDown(() async {
      await bloc.close();
      await GetIt.I.reset();
    });
    await tester.pumpWidget(MaterialApp(
        home: Scaffold(
      body: Column(children: [
        BlocProvider.value(value: bloc, child: const ListRoutes())
      ]),
    )));
    await tester.pumpAndSettle(const Duration(seconds: 2));
    expect(find.text('Готовых маршрутов пока нет'), findsOneWidget);
    expect(find.text('test'), findsNothing);
  });
}
