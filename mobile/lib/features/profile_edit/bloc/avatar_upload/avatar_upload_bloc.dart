import 'dart:io';

import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'avatar_upload_event.dart';

part 'avatar_upload_state.dart';

class AvatarUploadBloc extends Bloc<AvatarUploadEvent, AvatarUploadState> {
  late final AuthRepository _authRepository;

  AvatarUploadBloc() : super(const AvatarUploadState()) {
    _authRepository = GetIt.I<AuthRepository>();

    on<AvatarPickedEvent>((event, emit) {
      emit(state.copyWith(image: event.image));
    });

    on<AvatarUploadLoadingEvent>((event, emit) async {
      try {
        emit(state.copyWith(status: RequestStatus.loading));
        await _authRepository.uploadAvatar(state.image!);

        final newState =
            state.copyWith(status: RequestStatus.success, nullImage: true);
        return emit(newState);
      } catch (e) {
        return emit(state.copyWith(status: RequestStatus.error));
      }
    });
  }
}
