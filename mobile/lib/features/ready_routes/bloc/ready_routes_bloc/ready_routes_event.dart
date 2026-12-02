part of 'ready_routes_bloc.dart';

abstract class ReadyRoutesEvent extends Equatable {
  const ReadyRoutesEvent();
}

class ReadyRoutesLoadingEvent extends ReadyRoutesEvent {
  @override
  List<Object> get props => [];
}
