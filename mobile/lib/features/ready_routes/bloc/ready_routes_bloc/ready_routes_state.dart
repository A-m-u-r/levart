part of 'ready_routes_bloc.dart';

class ReadyRoutesState extends Equatable {
  final RequestStatus status;
  final List<PreviewReadyRoute> routes;

  const ReadyRoutesState({
    this.status = RequestStatus.initial,
    this.routes = const [],
  });

  ReadyRoutesState copyWith({
    RequestStatus? status,
    List<PreviewReadyRoute>? routes,
  }) {
    return ReadyRoutesState(
      status: status ?? this.status,
      routes: routes ?? this.routes,
    );
  }

  @override
  List<Object?> get props => [status, routes];
}
