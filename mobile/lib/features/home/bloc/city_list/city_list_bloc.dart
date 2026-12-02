import 'package:equatable/equatable.dart';
import 'package:first/shared/models/city/city.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'city_list_event.dart';

part 'city_list_state.dart';

class CityListBloc extends Bloc<CityListEvent, CityListState> {
  late final CityRepository _cityRepository;
  int currentPage = 0;

  CityListBloc() : super(CityListInitial()) {
    _cityRepository = GetIt.I<CityRepository>();

    on<CityListLoadEvent>((event, emit) async {
      emit(LoadingStateCityList());
      try {
        final cities = await _cityRepository.getMany();
        emit(LoadedStateCityList(cities: cities));
      } catch (ex) {
        emit(FailureStateCityList(ex.toString()));
      }
    });
  }
}
