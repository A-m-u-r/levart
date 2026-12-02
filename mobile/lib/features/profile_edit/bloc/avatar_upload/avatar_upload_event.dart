part of 'avatar_upload_bloc.dart';

abstract class AvatarUploadEvent extends Equatable {
  const AvatarUploadEvent();
}

class AvatarUploadLoadingEvent extends AvatarUploadEvent {
  const AvatarUploadLoadingEvent();

  @override
  List<Object?> get props => [];
}

class AvatarPickedEvent extends AvatarUploadEvent {
  final File image;

  const AvatarPickedEvent({required this.image});

  @override
  List<Object?> get props => [image];
}
