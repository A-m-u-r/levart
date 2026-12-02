part of 'my_routes_bloc.dart';

class MyRoutesState extends Equatable {
  final RequestStatus status;
  final List<ShortRoute> routes;
  final String? error;

  const MyRoutesState({
    this.status = RequestStatus.initial,
    this.routes = const [],
    this.error,
  });

  MyRoutesState copyWith({
    RequestStatus? status,
    List<ShortRoute>? routes,
    String? error,
  }) {
    return MyRoutesState(
      status: status ?? this.status,
      routes: routes ?? this.routes,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, routes, error];
}
