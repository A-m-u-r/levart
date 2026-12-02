import 'package:first/app/bloc/bloc.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/svg.dart';

class ProfileInfo extends StatelessWidget {
  const ProfileInfo({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, state) {
        if (state is ProfileSuccessState) {
          final user = state.user;
          return Column(
            children: [
              Container(
                alignment: Alignment.center,
                padding: const EdgeInsets.only(top: 32),
                child: const Text(
                  'Профиль',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Color(0xFF1B1E28),
                    fontSize: 18,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
              Container(
                height: 95,
                width: 95,
                margin: const EdgeInsets.only(top: 50),
                decoration: const ShapeDecoration(shape: OvalBorder()),
                child: user.avatarPath != null
                    ? CircleAvatar(
                        backgroundImage:
                            NetworkImage('$baseUrl/${user.avatarPath}'),
                      )
                    : SvgPicture.asset('assets/default_avatar.svg'),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '${user.surname ?? 'Фамилия'} ${user.name ?? 'Имя'}',
                  style: const TextStyle(
                    color: Color(0xFF1B1E28),
                    fontSize: 24,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  user.email,
                  style: const TextStyle(
                    color: Color(0xFF7C838D),
                    fontSize: 14,
                    fontFamily: 'Inter',
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ),
            ],
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
