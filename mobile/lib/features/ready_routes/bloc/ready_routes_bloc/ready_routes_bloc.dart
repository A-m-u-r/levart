import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'ready_routes_event.dart';

part 'ready_routes_state.dart';

class ReadyRoutesBloc extends Bloc<ReadyRoutesEvent, ReadyRoutesState> {
  late final ReadyRouteRepository _readyRouteRepository;

  ReadyRoutesBloc() : super(const ReadyRoutesState()) {
    _readyRouteRepository = GetIt.I<ReadyRouteRepository>();

    on<ReadyRoutesLoadingEvent>((event, emit) async {
      emit(state.copyWith(status: RequestStatus.loading));
      try {
        final routes = await _readyRouteRepository.getReadyRoutes();
        emit(state.copyWith(status: RequestStatus.success, routes: routes));
      } catch (ex) {
        emit(state.copyWith(status: RequestStatus.error));
      }
    });
  }
}
