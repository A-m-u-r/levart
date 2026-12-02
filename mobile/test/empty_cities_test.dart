import 'package:dio/dio.dart';
import 'package:first/features/home/bloc/bloc.dart';
import 'package:first/features/home/ui/widgets/cities_list.dart';
import 'package:first/shared/models/city/city.dart';
import 'package:first/shared/repositories/city_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';

class EmptyCities extends CityRepository {
  @override
  Future<List<City>> getMany([int? countryId]) async => [];
}

void main() {
  testWidgets('empty city list gives a useful message', (tester) async {
    GetIt.I.registerSingleton<Dio>(Dio());
    GetIt.I.registerSingleton<CityRepository>(EmptyCities());
    final bloc = CityListBloc()..add(CityListLoadEvent());
    addTearDown(() async { await bloc.close(); await GetIt.I.reset(); });
    await tester.pumpWidget(MaterialApp(home: Scaffold(
      body: Column(children: [BlocProvider.value(value: bloc, child: const CitiesList())]),
    )));
    await tester.pumpAndSettle();
    expect(find.text('Городов пока нет'), findsOneWidget);
  });
}
