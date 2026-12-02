import 'dart:io';

import 'package:first/app/bloc/bloc.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../bloc/bloc.dart';

class PickedAvatar extends StatelessWidget {
  const PickedAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 40),
      child: GestureDetector(
        onTap: () => _pickAvatar(context),
        child: BlocConsumer<AvatarUploadBloc, AvatarUploadState>(
          listener: (context, state) {
            if (state.status == RequestStatus.success) {
              BlocProvider.of<ProfileBloc>(context)
                  .add(const ProfileLoadingEvent());
            }
          },
          builder: (context, state) {
            return BlocBuilder<ProfileBloc, ProfileState>(
              builder: (context, profileState) {
                User? user;
                String? profileAvatar;
                if (profileState is ProfileSuccessState) {
                  user = profileState.user;
                  profileAvatar = user.avatarPath;
                }
                final image = state.image;

                final children = <Widget>[];

                if (image != null) {
                  children.add(CircleAvatar(
                    backgroundImage: FileImage(image),
                    radius: 50,
                  ));
                } else if (profileAvatar != null) {
                  children.add(Column(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundImage:
                            NetworkImage('$baseUrl/$profileAvatar'),
                      ),
                    ],
                  ));
                } else {
                  children.add(const DefaultAvatar());
                }

                children.add(
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '${user?.surname ?? 'Фамилия'} ${user?.name ?? 'Имя'}',
                      style: const TextStyle(
                        color: Color(0xFF1B1E28),
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w500,
                        height: 1.42,
                      ),
                    ),
                  ),
                );

                if (image != null) {
                  children.add(GestureDetector(
                    onTap: () => _uploadAvatar(context),
                    child: Text('Изменить фото профиля',
                        textAlign: TextAlign.center,
                        style: Theme.of(context)
                            .textTheme
                            .bodySmall
                            ?.copyWith(color: const Color(0xFF01FAF0))),
                  ));
                }

                return Column(children: children);
              },
            );
          },
        ),
      ),
    );
  }

  void _pickAvatar(BuildContext context) async {
    final image = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (image != null) {
      final file = File(image.path);
      if (context.mounted) {
        BlocProvider.of<AvatarUploadBloc>(context)
            .add(AvatarPickedEvent(image: file));
      }
    }
  }

  void _uploadAvatar(BuildContext context) async {
    BlocProvider.of<AvatarUploadBloc>(context)
        .add(const AvatarUploadLoadingEvent());
  }
}
