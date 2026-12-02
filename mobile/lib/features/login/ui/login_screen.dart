import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/app/managers/managers.dart';
import 'package:first/app/router/router.dart';
import 'package:first/features/login/bloc/bloc.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

@RoutePage()
class LoginScreen extends StatefulWidget {
  final bool isFromQuiz;

  const LoginScreen(
      {super.key, @PathParam('isFromQuiz') this.isFromQuiz = false});

  @override
  State<StatefulWidget> createState() {
    return _LoginState();
  }
}

class _LoginState extends State<LoginScreen> {
  late final _formKey = GlobalKey<FormState>();
  bool isShowPassword = true;

  @override
  void initState() {
    super.initState();
    checkAuth();
  }

  void checkAuth() async {
    if (!context.mounted) {
      return;
    }
    final token = await GetIt.I<UserManager>().getToken();
    if (token != null) {
      context.router.replace(const HomeRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      //canPop: false,
      child: BlocProvider(
        create: (context) => LoginBloc(),
        child: BlocConsumer<LoginBloc, LoginState>(
          listener: (context, state) {
            if (state is LoginSuccess) {
              BlocProvider.of<ProfileBloc>(context)
                  .add(const ProfileLoadingEvent());
              if (widget.isFromQuiz) {
                context.router.maybePop(true);
                return;
              }
              context.router.replace(const HomeRoute());
            } else if (state is LoginError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: Colors.red,
                  content: Text(state.error),
                ),
              );
            }
          },
          builder: (BuildContext context, LoginState state) {
            final isLoading = state is LoginLoading;

            return KeyboardHide(
              child: Scaffold(
                  backgroundColor: Colors.white,
                  body: SafeArea(
                    child: Form(
                      key: _formKey,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 30),
                              child: Text(
                                'Войти в аккаунт',
                                style: TextStyle(
                                  color: Color(0xFF1B1E28),
                                  fontSize: 26,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.only(top: 32),
                                  child: CustomTextField(
                                    decoration: const InputDecoration(
                                        hintText: 'levart@gmail.com'),
                                    onChanged: (text) {
                                      BlocProvider.of<LoginBloc>(context)
                                          .email = text;
                                    },
                                    validator: (text) {
                                      if (text == null || text.isEmpty) {
                                        return 'Введите email';
                                      } else if (!validateEmail(text)) {
                                        return 'Введите корректный email';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 25),
                                  child: CustomTextField(
                                    obscureText: isShowPassword,
                                    decoration: InputDecoration(
                                        suffixIcon: IconButton(
                                          onPressed: () {
                                            setState(() {
                                              isShowPassword = !isShowPassword;
                                            });
                                          },
                                          splashColor: Colors.transparent,
                                          highlightColor: Colors.transparent,
                                          icon: !isShowPassword
                                              ? const Icon(
                                                  Icons.remove_red_eye,
                                                )
                                              : SvgPicture.asset(
                                                  'assets/eye.svg',
                                                  fit: BoxFit.contain,
                                                ),
                                        ),
                                        hintText: '********'),
                                    onChanged: (text) {
                                      BlocProvider.of<LoginBloc>(context)
                                          .password = text;
                                    },
                                    validator: (text) {
                                      if (text == null || text.isEmpty) {
                                        return 'Введите пароль';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 50),
                              child: GradientButton(
                                  onPressed: isLoading
                                      ? noop
                                      : () {
                                          BlocProvider.of<LoginBloc>(context)
                                              .add(LoginLoadingEvent());
                                        },
                                  child: isLoading
                                      ? const CircularProgressIndicator()
                                      : Padding(
                                          padding: const EdgeInsets.all(6),
                                          child: Text(
                                            'Войти',
                                            style: Theme.of(context)
                                                .textTheme
                                                .labelMedium,
                                          ),
                                        )),
                            ),
                            Padding(
                              padding: const EdgeInsets.only(top: 20),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const Text('Нет аккаунта?',
                                      style: TextStyle(
                                        color: Color(0xFF707B81),
                                        fontSize: 14,
                                        fontFamily: 'Inter',
                                        fontWeight: FontWeight.w400,
                                      )),
                                  TextButton(
                                    onPressed: () {
                                      context.router
                                          .replace(const RegisterRoute());
                                    },
                                    child: const Text(
                                      'Зарегистрироваться',
                                      style: TextStyle(
                                        color: lightBlue,
                                      ),
                                    ),
                                  )
                                ],
                              ),
                            )
                          ],
                        ),
                      ),
                    ),
                  )),
            );
          },
        ),
      ),
    );
  }
}
