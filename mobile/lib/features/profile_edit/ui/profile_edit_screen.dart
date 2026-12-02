import 'package:auto_route/annotations.dart';
import 'package:first/features/profile_edit/bloc/bloc.dart';
import 'package:first/features/profile_edit/ui/profile_edit_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class ProfileEditScreen extends StatelessWidget {
  const ProfileEditScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => ProfileEditBloc()),
        BlocProvider(create: (_) => AvatarUploadBloc()),
      ],
      child: const ProfileEditView(),
    );
  }
}
