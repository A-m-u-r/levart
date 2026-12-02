import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'change_password_event.dart';

part 'change_password_state.dart';

class ChangePasswordBloc
    extends Bloc<ChangePasswordEvent, ChangePasswordState> {
  late final AuthRepository _authRepository;
  String oldPassword = '';
  String newPassword = '';
  String newPasswordAgain = '';

  ChangePasswordBloc() : super(ChangePasswordInitial()) {
    _authRepository = GetIt.I<AuthRepository>();

    on<ChangePasswordLoadingEvent>((event, emit) async {
      if (oldPassword.isEmpty ||
          newPassword.isEmpty ||
          newPasswordAgain.isEmpty) {
        return;
      }

      emit(ChangePasswordLoading());
      try {
        final changePasswordModel = ChangePassword(
            oldPassword: oldPassword,
            newPassword: newPassword,
            newPasswordAgain: newPasswordAgain);
        await _authRepository.changePassword(changePasswordModel);
        emit(ChangePasswordSuccess());
      } catch (ex) {
        emit(ChangePasswordError());
      }
    });
  }
}
