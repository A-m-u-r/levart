import 'package:auto_route/auto_route.dart';
import 'package:first/app/router/router.dart';
import 'package:first/features/register/bloc/bloc.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';

@RoutePage()
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late final _formKey = GlobalKey<FormState>();
  bool isShowPassword = false;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => RegisterBloc(),
      child: KeyboardHide(
        child: Scaffold(
          backgroundColor: Colors.white,
          body: SafeArea(
            child: Form(
              key: _formKey,
              child: BlocConsumer<RegisterBloc, RegisterState>(
                listener: (context, state) {
                  if (state.status == RequestStatus.success) {
                    context.router.replace(LoginRoute());
                  } else if (state.status == RequestStatus.error) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      backgroundColor: Colors.red,
                      content: Text(state.error ?? ''),
                    ));
                  }
                },
                builder: (context, state) {
                  final isLoading = state.status == RequestStatus.loading;

                  return SingleChildScrollView(
                    child: Padding(
                    padding: const EdgeInsets.only(left: 20, right: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Зарегистрироваться',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Color(0xFF1B1E28),
                            fontSize: 26,
                            fontFamily: 'Inter',
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(top: 64),
                              child: CustomTextField(
                                onChanged: (text) {
                                  BlocProvider.of<RegisterBloc>(context).email =
                                      text;
                                },
                                decoration: const InputDecoration(
                                    hintText: 'levart@gmail.com'),
                                validator: (text) {
                                  if (text == null || text.isEmpty) {
                                    return 'Введите email';
                                  } else if (!validateEmail(text)) {
                                    return 'Некорректный email';
                                  }
                                  return null;
                                },
                              ),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 24),
                              child: CustomTextField(
                                onChanged: (text) {
                                  BlocProvider.of<RegisterBloc>(context)
                                      .password = text;
                                },
                                keyboardType: TextInputType.visiblePassword,
                                decoration: InputDecoration(
                                    suffixIcon: IconButton(
                                        splashColor: Colors.transparent,
                                        highlightColor: Colors.transparent,
                                        onPressed: () {
                                          setState(() {
                                            isShowPassword = !isShowPassword;
                                          });
                                        },
                                        icon: !isShowPassword
                                            ? const Icon(Icons.visibility)
                                            : SvgPicture.asset(
                                                'assets/eye.svg',
                                              )),
                                    hintText: '********'),
                                validator: (text) {
                                  if (text == null || text.isEmpty) {
                                    return 'Введите пароль';
                                  }
                                  return null;
                                },
                                obscureText: isShowPassword,
                              ),
                            ),
                            const Padding(
                              padding: EdgeInsets.only(top: 12, left: 4),
                              child: Text(
                                    'Пароль должен содержать минимум 8 символов',
                                    textAlign: TextAlign.start,
                                    style: TextStyle(
                                      color: Color(0xFF7C838D),
                                      fontSize: 12,
                                      fontFamily: 'Inter',
                                      fontWeight: FontWeight.w400,
                                    ),
                              ),
                            ),
                          ],
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 32),
                          child: GradientButton(
                            onPressed: isLoading
                                ? noop
                                : () {
                                    BlocProvider.of<RegisterBloc>(context)
                                        .add(RegisterLoadingEvent());
                                  },
                            child: SizedBox(
                              height: 30,
                              child: isLoading
                                  ? const CircularProgressIndicator()
                                  : const Text('Зарегистрироваться'),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(top: 20),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Text(
                                'Уже есть аккаунт?',
                                style: TextStyle(
                                  color: Color(0xFF707B81),
                                  fontSize: 14,
                                  fontFamily: 'Inter',
                                  fontWeight: FontWeight.w400,
                                ),
                              ),
                              TextButton(
                                  onPressed: () {
                                    context.router.replace(LoginRoute());
                                  },
                                  child: const Text(
                                    'Войти',
                                    style: TextStyle(
                                      color: lightBlue,
                                    ),
                                  )),
                            ],
                          ),
                        )
                      ],
                    ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
