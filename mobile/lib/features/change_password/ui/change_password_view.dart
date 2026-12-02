import 'package:auto_route/auto_route.dart';
import 'package:first/features/change_password/bloc/bloc.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/widgets/button_back.dart';
import 'package:first/shared/widgets/custom_text_field.dart';
import 'package:first/shared/widgets/gradient_button.dart';
import 'package:first/shared/widgets/keyboard_hide.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ChangePasswordView extends StatelessWidget {
  const ChangePasswordView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<ChangePasswordBloc, ChangePasswordState>(
      listener: (context, state) {
        if (state is ChangePasswordSuccess) {
          context.router.back();
        }
      },
      child: KeyboardHide(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SingleChildScrollView(
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    const Padding(
                      padding: EdgeInsets.only(top: 10),
                      child: Row(
                        children: [ButtonBack()],
                      ),
                    ),
                    const Text(
                      'Изменить пароль',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Color(0xFF1B1E28),
                        fontSize: 26,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 50),
                      child: CustomTextField(
                        onChanged: (value) {
                          BlocProvider.of<ChangePasswordBloc>(context)
                              .oldPassword = value;
                        },
                        decoration:
                            const InputDecoration(hintText: 'Старый пароль'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: CustomTextField(
                        onChanged: (value) {
                          BlocProvider.of<ChangePasswordBloc>(context)
                              .newPassword = value;
                        },
                        decoration: const InputDecoration(hintText: 'Пароль'),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: CustomTextField(
                        onChanged: (value) {
                          BlocProvider.of<ChangePasswordBloc>(context)
                              .newPasswordAgain = value;
                        },
                        decoration:
                            const InputDecoration(hintText: 'Повторите пароль'),
                      ),
                    ),
                    BlocBuilder<ChangePasswordBloc, ChangePasswordState>(
                        builder: (context, state) {
                      final isLoading = state is ChangePasswordLoading;

                      return Padding(
                        padding: const EdgeInsets.only(top: 40, bottom: 20),
                        child: GradientButton(
                            onPressed: () {
                              if (isLoading) {
                                return;
                              }

                              BlocProvider.of<ChangePasswordBloc>(context)
                                  .add(ChangePasswordLoadingEvent());
                            },
                            child: isLoading
                                ? const CircularProgressIndicator()
                                : const Text('Изменить')),
                      );
                    })
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
