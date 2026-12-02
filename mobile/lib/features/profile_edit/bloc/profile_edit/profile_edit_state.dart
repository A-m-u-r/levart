part of 'profile_edit_bloc.dart';

class ProfileEditState extends Equatable {
  final RequestStatus status;

  const ProfileEditState({this.status = RequestStatus.initial});

  ProfileEditState copyWith({RequestStatus? status}) {
    return ProfileEditState(status: status ?? this.status);
  }

  @override
  List<Object?> get props => [status];
}
