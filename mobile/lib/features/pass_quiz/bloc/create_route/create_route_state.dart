part of 'create_route_bloc.dart';

abstract class CreateRouteState extends Equatable {
  const CreateRouteState();
}

class CreateRouteInitial extends CreateRouteState {
  @override
  List<Object> get props => [];
}

class CreateRouteLoadingState extends CreateRouteState {
  @override
  List<Object> get props => [];
}

class CreateRouteSuccessState extends CreateRouteState {
  final RouteModel route;

  const CreateRouteSuccessState({required this.route});

  @override
  List<Object?> get props => [route];
}

class CreateRouteFailureState extends CreateRouteState {
  final String message;

  const CreateRouteFailureState({required this.message});

  @override
  List<Object?> get props => [message];
}
