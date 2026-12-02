import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/app/managers/managers.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/repositories/auth_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:url_launcher/url_launcher.dart';

import 'widgets.dart';

class Buttons extends StatelessWidget {
  const Buttons({super.key});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          ActionButton(
            svgPath: 'assets/profile.svg',
            title: 'Редактировать профиль',
            onPressed: () {
              context.router.push(const ProfileEditRoute());
            },
          ),
          /*ActionButton(
            svgPath: 'assets/tag.svg',
            title: 'Избранное',
            onPressed: () {},
          ),*/
          ActionButton(
            svgPath: 'assets/plane.svg',
            title: 'Мои маршруты',
            onPressed: () {
              context.router.push(const MyRoutesRoute());
            },
          ),
          ActionButton(
            title: 'Изменить пароль',
            onPressed: () {
              context.router.push(const ChangePasswordRoute());
            },
            child: const Icon(Icons.password),
          ),
          ActionButton(
            title: 'Удалить профиль',
            onPressed: () => _removeProfile(context),
            child: const Icon(Icons.delete_outline),
          ),
          ActionButton(
            title: 'Лицензионное соглашение',
            onPressed: () async {
              if (await canLaunchUrl(licenseUrl)) {
                await launchUrl(licenseUrl, mode: LaunchMode.inAppWebView);
                return;
              }
            },
            child: const Icon(Icons.verified_outlined),
          ),
          ActionButton(
            title: 'Выйти',
            onPressed: () => _exitProfile(context),
            child: const Icon(Icons.logout),
          )
        ],
      ),
    );
  }

  void _exitProfile(BuildContext context) async {
    BlocProvider.of<ProfileBloc>(context).add(const ProfileLogoutEvent());
    await GetIt.I<UserManager>().logout();
    if (context.mounted) {
      context.router.replace(const HomeRoute());
    }
  }

  Future<void> _removeProfile(BuildContext context) async {
    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return AlertDialog(
          title: Text(
            'Вы действительно хотите удалить профиль?',
            style: Theme.of(context)
                .textTheme
                .bodyMedium
                ?.copyWith(color: Colors.black),
          ),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                Text(
                  'Это действие невозможно отменить.',
                  style: Theme.of(context)
                      .textTheme
                      .bodySmall
                      ?.copyWith(color: Colors.black),
                ),
              ],
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: Text(
                    'Отмена',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.black),
                  ),
                ),
                TextButton(
                  onPressed: () async {
                    await GetIt.I<AuthRepository>().removeProfile();
                    if (context.mounted) {
                      _exitProfile(context);
                      context.router.replace(LoginRoute());
                    }
                  },
                  child: Text(
                    'Удалить',
                    style: Theme.of(context)
                        .textTheme
                        .bodySmall
                        ?.copyWith(color: Colors.black),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
    //await GetIt.I<AuthRepository>().removeProfile();
  }
}
