import 'package:auto_route/annotations.dart';
import 'package:first/features/change_password/bloc/bloc.dart';
import 'package:first/features/change_password/ui/change_password_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class ChangePasswordScreen extends StatelessWidget {
  const ChangePasswordScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ChangePasswordBloc(),
      child: const ChangePasswordView(),
    );
  }
}
