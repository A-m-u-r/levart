import 'package:equatable/equatable.dart';
import 'package:first/app/managers/user_manager.dart';
import 'package:first/shared/helpers/get_response_message.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'login_event.dart';

part 'login_state.dart';

class LoginBloc extends Bloc<LoginEvent, LoginState> {
  late final AuthRepository _authRepository;
  late final UserManager _userManager;
  String? email;
  String? password;

  LoginBloc() : super(const LoginInitial()) {
    _authRepository = GetIt.I<AuthRepository>();
    _userManager = GetIt.I<UserManager>();

    on<LoginEvent>((event, emit) async {
      emit(const LoginLoading());
      try {
        final result = await _authRepository.login(email!, password!);
        await _userManager.setToken(result.accessToken);
        emit(const LoginSuccess());
      } catch (ex) {
        String error = getResponseMessage(ex);
        emit(LoginError(error: error));
      }
    });
  }
}
