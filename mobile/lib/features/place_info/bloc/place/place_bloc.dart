import 'package:equatable/equatable.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'place_event.dart';

part 'place_state.dart';

class PlaceBloc extends Bloc<PlaceEvent, PlaceState> {
  late final PlaceRepository _placeRepository;

  PlaceBloc() : super(const PlaceState()) {
    _placeRepository = GetIt.I<PlaceRepository>();

    on<PlaceLoadingEvent>((event, emit) async {
      emit(state.copyWith(status: RequestStatus.loading));
      try {
        final data = await _placeRepository.getOne(event.placeId);
        emit(state.copyWith(status: RequestStatus.success, placeFull: data));
      } catch (e) {
        final errorMessage = getResponseMessage(e);
        emit(state.copyWith(status: RequestStatus.error, error: errorMessage));
      }
    });
  }
}
