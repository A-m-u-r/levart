import 'package:equatable/equatable.dart';
import 'package:first/shared/helpers/get_response_message.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'my_routes_event.dart';

part 'my_routes_state.dart';

class MyRoutesBloc extends Bloc<MyRoutesEvent, MyRoutesState> {
  late final RouteRepository _routeRepository;

  MyRoutesBloc() : super(const MyRoutesState()) {
    _routeRepository = GetIt.I<RouteRepository>();

    on<MyRoutesLoadingEvent>((event, emit) async {
      emit(state.copyWith(
        status: RequestStatus.loading,
      ));
      try {
        final routes = await _routeRepository.getMyRoutes();
        emit(state.copyWith(status: RequestStatus.success, routes: routes));
      } catch (ex) {
        final error = getResponseMessage(ex);
        emit(state.copyWith(status: RequestStatus.error, error: error));
      }
    });
  }
}
