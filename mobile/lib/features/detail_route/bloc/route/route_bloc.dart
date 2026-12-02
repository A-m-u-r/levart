import 'package:equatable/equatable.dart';
import 'package:first/shared/helpers/get_response_message.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'route_event.dart';

part 'route_state.dart';

class RouteBloc extends Bloc<RouteEvent, RouteState> {
  late final RouteRepository routeRepository;
  late final PlaceRepository placeRepository;

  RouteBloc() : super(const RouteState()) {
    routeRepository = GetIt.I<RouteRepository>();
    placeRepository = GetIt.I<PlaceRepository>();

    on<RouteLoadingEvent>((event, emit) async {
      emit(state.copyWith(status: RequestStatus.loading));

      try {
        final route = await routeRepository.getRoute(event.id);
        emit(state.copyWith(route: route, status: RequestStatus.success));
      } catch (ex) {
        final error = getResponseMessage(ex);
        emit(state.copyWith(error: error, status: RequestStatus.error));
      }
    });

    on<RouteSuccessEvent>((event, emit) async {
      try {
        emit(
            state.copyWith(route: event.route!, status: RequestStatus.success));
      } catch (ex) {
        final error = getResponseMessage(ex);
        emit(state.copyWith(error: error, status: RequestStatus.error));
      }
    });

    on<RouteUpdateLocationEvent>((event, emit) async {
      final route = state.route;
      if (route == null) {
        return;
      }
      emit(state.copyWith(
          loadingPlaceId: event.locationId, clearEditError: true));
      try {
        final day = route.oneDayRoutes[event.dayIndex];
        final updated = await placeRepository.replacePlace(
            route, day.day, event.locationId);
        emit(state.copyWith(route: updated, loadingPlaceId: -1));
      } catch (error) {
        final message = error is StateError
            ? error.message
            : 'Не удалось заменить место. Попробуйте ещё раз.';
        emit(state.copyWith(loadingPlaceId: -1, editError: message));
      }
    });

    on<RouteChangeDayEvent>((event, emit) async {
      emit(state.copyWith(currentDay: event.day));
    });

    on<RouteChangeGuideEvent>((event, emit) async {
      emit(state.copyWith(isGuide: event.isGuide));
    });
  }
}
