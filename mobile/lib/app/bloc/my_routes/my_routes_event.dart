part of 'my_routes_bloc.dart';

abstract class MyRoutesEvent extends Equatable {
  const MyRoutesEvent();
}

class MyRoutesLoadingEvent extends MyRoutesEvent {
  const MyRoutesLoadingEvent();

  @override
  List<Object> get props => [];
}
