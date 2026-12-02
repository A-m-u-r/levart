import 'package:equatable/equatable.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'register_event.dart';

part 'register_state.dart';

class RegisterBloc extends Bloc<RegisterEvent, RegisterState> {
  String? email;
  String? password;
  late final AuthRepository _authRepository;

  RegisterBloc() : super(const RegisterState()) {
    _authRepository = GetIt.I<AuthRepository>();
    on<RegisterLoadingEvent>((event, emit) async {
      emit(state.copyWith(status: RequestStatus.loading));
      try {
        await _authRepository.register(email!, password!);
        emit(state.copyWith(status: RequestStatus.success));
      } catch (ex) {
        final error = getResponseMessage(ex);
        emit(state.copyWith(
          status: RequestStatus.error,
          error: error,
        ));
      }
    });
  }
}
