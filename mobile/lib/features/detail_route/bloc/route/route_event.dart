part of 'route_bloc.dart';

abstract class RouteEvent extends Equatable {
  const RouteEvent();
}

class RouteLoadingEvent extends RouteEvent {
  final int id;

  const RouteLoadingEvent(this.id);

  @override
  List<Object?> get props => [id];
}

class RouteSuccessEvent extends RouteEvent {
  final RouteModel? route;

  const RouteSuccessEvent({this.route});

  @override
  List<Object?> get props => [route];
}

class RouteUpdateLocationEvent extends RouteEvent {
  final int locationId;
  final int dayIndex;
  final int placeIndex;

  const RouteUpdateLocationEvent({
    required this.locationId,
    required this.dayIndex,
    required this.placeIndex,
  });

  @override
  List<Object?> get props => [locationId, dayIndex, placeIndex];
}

class RouteChangeDayEvent extends RouteEvent {
  final int day;

  const RouteChangeDayEvent(this.day);

  @override
  List<Object?> get props => [day];
}

class RouteChangeGuideEvent extends RouteEvent {
  final bool isGuide;

  const RouteChangeGuideEvent(this.isGuide);

  @override
  List<Object?> get props => [isGuide];
}
