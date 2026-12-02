part of 'place_bloc.dart';

class PlaceState extends Equatable {
  final RequestStatus status;
  final PlaceFull? placeFull;
  final String? error;

  const PlaceState({
    this.status = RequestStatus.initial,
    this.placeFull,
    this.error,
  });

  PlaceState copyWith({
    RequestStatus? status,
    PlaceFull? placeFull,
    String? error,
  }) {
    return PlaceState(
      status: status ?? this.status,
      placeFull: placeFull ?? this.placeFull,
      error: error ?? this.error,
    );
  }

  @override
  List<Object?> get props => [status, placeFull, error];
}
