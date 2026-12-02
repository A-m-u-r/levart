import 'package:equatable/equatable.dart';
import 'package:first/shared/models/country/country.dart';
import 'package:first/shared/repositories/country_repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'countries_list_event.dart';

part 'countries_list_state.dart';

class CountriesListBloc extends Bloc<CountriesListEvent, CountriesListState> {
  late final CountryRepository countryRepository;

  CountriesListBloc() : super(CountriesListInitial()) {
    countryRepository = GetIt.I<CountryRepository>();

    on<CountriesListLoadingEvent>((event, emit) async {
      emit(CountriesListLoading());
      try {
        final countries = await countryRepository.getMany();
        emit(CountriesListLoaded(countries: countries));
      } catch (ex) {
        emit(FailureCountriesListLoaded(ex.toString()));
      }
    });
  }
}
