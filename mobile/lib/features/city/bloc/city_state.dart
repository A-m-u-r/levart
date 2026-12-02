part of 'city_bloc.dart';

abstract class CityState extends Equatable {
  const CityState();
}

class CityInitial extends CityState {
  @override
  List<Object> get props => [];
}

class CityLoadingState extends CityState {
  @override
  List<Object?> get props => [];
}

class CityLoadedState extends CityState {
  final City city;

  const CityLoadedState({required this.city});

  @override
  List<Object?> get props => [];
}

class CityFailureState extends CityState {
  final String message;

  const CityFailureState(this.message);

  @override
  List<Object?> get props => [];
}
