part of 'countries_list_bloc.dart';

abstract class CountriesListState extends Equatable {
  const CountriesListState();
}

class CountriesListInitial extends CountriesListState {
  @override
  List<Object> get props => [];
}

class CountriesListLoading extends CountriesListState {
  @override
  List<Object?> get props => [];
}

class CountriesListLoaded extends CountriesListState {
  final List<Country> countries;

  const CountriesListLoaded({required this.countries});

  @override
  List<Object?> get props => [countries];
}

@immutable
class FailureCountriesListLoaded extends CountriesListState {
   final String message;

  const FailureCountriesListLoaded(this.message);

  @override
  List<Object?> get props => [];
}
