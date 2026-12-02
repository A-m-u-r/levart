part of 'profile_edit_bloc.dart';

abstract class ProfileEditEvent extends Equatable {
  const ProfileEditEvent();
}

class ProfileEditLoadingEvent extends ProfileEditEvent {
  @override
  List<Object?> get props => [];
}
