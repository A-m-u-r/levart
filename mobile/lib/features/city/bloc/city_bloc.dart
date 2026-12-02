import 'package:dio/dio.dart';
import 'package:equatable/equatable.dart';
import 'package:first/shared/helpers/get_response_message.dart';
import 'package:first/shared/models/city/city.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'city_event.dart';

part 'city_state.dart';

class CityBloc extends Bloc<CityEvent, CityState> {
  late final CityRepository _cityRepository;

  CityBloc() : super(CityInitial()) {
    _cityRepository = GetIt.I<CityRepository>();

    on<CityLoadingEvent>((event, emit) async {
      try {
        final city = await _cityRepository.getOne(event.cityId);
        emit(CityLoadedState(city: city));
      } on DioException catch (ex) {
        final error = getResponseMessage(ex);
        emit(CityFailureState(error));
      }
    });
  }
}
