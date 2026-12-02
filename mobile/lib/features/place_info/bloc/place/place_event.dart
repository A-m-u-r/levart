part of 'place_bloc.dart';

abstract class PlaceEvent extends Equatable {
  const PlaceEvent();
}

class PlaceLoadingEvent extends PlaceEvent {
  final int placeId;

  const PlaceLoadingEvent({required this.placeId});

  @override
  List<Object> get props => [placeId];
}
