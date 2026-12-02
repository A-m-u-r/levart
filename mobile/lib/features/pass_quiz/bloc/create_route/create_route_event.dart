part of 'create_route_bloc.dart';

abstract class CreateRouteEvent extends Equatable {
  const CreateRouteEvent();
}

class CreateRouteLoadingEvent extends CreateRouteEvent {
  final QuizResult quizResult;

  const CreateRouteLoadingEvent(this.quizResult);

  @override
  List<Object?> get props => [quizResult];
}

class CreateRouteSuccessEvent extends CreateRouteEvent {
  final RouteModel route;

  const CreateRouteSuccessEvent({required this.route});

  @override
  List<Object?> get props => [route];
}

class CreateRouteFailureEvent extends CreateRouteEvent {
  const CreateRouteFailureEvent();

  @override
  List<Object?> get props => [];
}
