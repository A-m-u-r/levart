import 'package:equatable/equatable.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/repositories.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

part 'profile_edit_event.dart';

part 'profile_edit_state.dart';

class ProfileEditBloc extends Bloc<ProfileEditEvent, ProfileEditState> {
  late final AuthRepository _authRepository;

  String? name;
  String? surname;
  String? city;
  String? phone;

  ProfileEditBloc() : super(const ProfileEditState()) {
    _authRepository = GetIt.I<AuthRepository>();

    on<ProfileEditLoadingEvent>((event, emit) async {
      emit(state.copyWith(status: RequestStatus.loading));
      try {
        String? phoneNumber;
        if (phone != null && phone!.startsWith('9')) {
          phoneNumber = '+7$phone';
        }

        final userUpdate =
            UserUpdate(name: name, surname: surname, city: city, phone: phoneNumber);
        await _authRepository.updateProfile(userUpdate);
        emit(state.copyWith(status: RequestStatus.success));
      } catch (ex) {
        emit(state.copyWith(status: RequestStatus.error));
      }
    });
  }
}
