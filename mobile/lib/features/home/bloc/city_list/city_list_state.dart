part of 'city_list_bloc.dart';

abstract class CityListState extends Equatable {
  const CityListState();
}

class CityListInitial extends CityListState {
  @override
  List<Object> get props => [];
}

class LoadingStateCityList extends CityListState {
  @override
  List<Object?> get props => [];
}

class LoadedStateCityList extends CityListState {
  final List<City> cities;

  const LoadedStateCityList({required this.cities});

  @override
  List<Object?> get props => [cities];
}

class FailureStateCityList extends CityListState {
  final String message;

  const FailureStateCityList(this.message);

  @override
  List<Object?> get props => [message];
}
