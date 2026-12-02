import 'package:equatable/equatable.dart';
import 'package:first/app/managers/managers.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../shared/repositories/repositories.dart';

part 'profile_event.dart';

part 'profile_state.dart';

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  late final AuthRepository _authRepository;

  ProfileBloc() : super(ProfileInitialState()) {
    _authRepository = GetIt.I<AuthRepository>();

    on<ProfileLoadingEvent>((event, emit) async {
      final token = await GetIt.I<UserManager>().getToken();
      if (token == null) {
        return;
      }

      emit(ProfileLoadingState());
      try {
        final user = await _authRepository.me();
        emit(ProfileSuccessState(user: user));
      } catch (e) {
        emit(ProfileErrorState(message: e.toString()));
      }
    });

    on<ProfileLogoutEvent>((event, emit) async {
      emit(ProfileInitialState());
    });
  }
}
