part of 'route_bloc.dart';

class RouteState extends Equatable {
  final RequestStatus status;
  final RouteModel? route;
  final String? error;
  final int loadingPlaceId;
  final bool isGuide;
  final int currentDay;
  final String? editError;

  const RouteState({
    this.status = RequestStatus.initial,
    this.route,
    this.error,
    this.loadingPlaceId = -1,
    this.isGuide = true,
    this.currentDay = 0,
    this.editError,
  });

  RouteState copyWith({
    RequestStatus? status,
    RouteModel? route,
    String? error,
    int? loadingPlaceId,
    bool? isGuide,
    int? currentDay,
    String? editError,
    bool clearEditError = false,
  }) {
    return RouteState(
      status: status ?? this.status,
      route: route ?? this.route,
      error: error ?? this.error,
      loadingPlaceId: loadingPlaceId ?? this.loadingPlaceId,
      isGuide: isGuide ?? this.isGuide,
      currentDay: currentDay ?? this.currentDay,
      editError: clearEditError ? null : (editError ?? this.editError),
    );
  }

  @override
  List<Object?> get props =>
      [status, route, error, loadingPlaceId, isGuide, currentDay, editError];
}
