part of 'city_list_bloc.dart';

abstract class CityListEvent extends Equatable {
  const CityListEvent();
}

class CityListLoadEvent extends CityListEvent {
  @override
  List<Object?> get props => [];
}
