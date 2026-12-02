part of 'map_info_bloc.dart';

class MapInfoState extends Equatable {
  final bool loading;

  const MapInfoState({this.loading = false});

  MapInfoState copyWith({bool? loading}) {
    return MapInfoState(
      loading: loading ?? this.loading,
    );
  }

  @override
  List<Object> get props => [loading];
}
