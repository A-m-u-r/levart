part of 'city_bloc.dart';

abstract class CityEvent extends Equatable {
  const CityEvent();
}

class CityLoadingEvent extends CityEvent {
  final int cityId;

  const CityLoadingEvent(this.cityId);
  @override
  List<Object?> get props => [];
}
