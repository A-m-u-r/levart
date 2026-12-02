part of 'profile_bloc.dart';

abstract class ProfileEvent extends Equatable {
  const ProfileEvent();
}

class ProfileLoadingEvent extends ProfileEvent {
  const ProfileLoadingEvent();

  @override
  List<Object> get props => [];
}

class ProfileLogoutEvent extends ProfileEvent {
  const ProfileLogoutEvent();

  @override
  List<Object?> get props => [];

}
