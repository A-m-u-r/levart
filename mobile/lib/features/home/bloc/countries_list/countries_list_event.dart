part of 'countries_list_bloc.dart';

abstract class CountriesListEvent extends Equatable {
  const CountriesListEvent();
}

class CountriesListLoadingEvent extends CountriesListEvent {
  @override
  List<Object?> get props => [];

}
