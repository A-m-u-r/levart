part of 'avatar_upload_bloc.dart';

class AvatarUploadState extends Equatable {
  final RequestStatus status;
  final File? image;

  const AvatarUploadState({this.status = RequestStatus.initial, this.image});

  AvatarUploadState copyWith({
    RequestStatus? status,
    File? image,
    bool? nullImage,
  }) {
    return AvatarUploadState(
      status: status ?? this.status,
      image: nullImage == true ? null : image ?? this.image,
    );
  }

  @override
  List<Object?> get props => [status, image];
}
