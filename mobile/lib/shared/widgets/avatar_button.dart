import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/app/managers/managers.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get_it/get_it.dart';

class AvatarButton extends StatelessWidget {
  const AvatarButton({super.key});

  void onTap(BuildContext context) async {
    final token = await GetIt.I<UserManager>().getToken();
    if (token == null && context.mounted) {
      context.router.push(LoginRoute());
    } else if (context.mounted) {
      context.router.push(const ProfileRoute());
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        String? userAvatar;
        if (state is ProfileSuccessState) {
          userAvatar = state.user.avatarPath;
        }

        return GestureDetector(
          onTap: () => onTap(context),
          child: Container(
              decoration: BoxDecoration(
                gradient: gradient,
                borderRadius: BorderRadius.circular(32),
              ),
              width: 40,
              height: 40,
              child: Container(
                padding: const EdgeInsets.all(3),
                child: userAvatar == null
                    ? SvgPicture.asset(
                        'assets/default_avatar.svg',
                        width: 35,
                        height: 35,
                        fit: BoxFit.scaleDown,
                      )
                    : CircleAvatar(
                        foregroundImage: NetworkImage('$baseUrl/$userAvatar'),
                      ),
              )),
        );
      },
    );
  }
}
