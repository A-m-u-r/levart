import 'package:equatable/equatable.dart';
import 'package:first/shared/models/quiz_result/quiz_result.dart';
import 'package:first/shared/models/route/route.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'create_route_event.dart';

part 'create_route_state.dart';

class CreateRouteBloc extends Bloc<CreateRouteEvent, CreateRouteState> {
  late final RouteRepository _routeRepository;

  CreateRouteBloc() : super(CreateRouteInitial()) {
    _routeRepository = GetIt.I<RouteRepository>();

    on<CreateRouteLoadingEvent>((event, emit) async {
      emit(CreateRouteLoadingState());
      try {
        final route = await _routeRepository.createRoute(event.quizResult);
        emit(CreateRouteSuccessState(route: route));
      } catch (ex) {
        emit(CreateRouteFailureState(message: ex.toString()));
      }
    });
  }
}
