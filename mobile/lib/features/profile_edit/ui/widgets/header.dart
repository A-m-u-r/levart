import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/bloc.dart';

class Header extends StatelessWidget {
  const Header({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 20, left: 20, right: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const ButtonBack(),
          const Text(
            'Редактировать',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Color(0xFF1B1E28),
              fontSize: 18,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
            ),
          ),
          TextButton(
            onPressed: () {
              BlocProvider.of<ProfileEditBloc>(context)
                  .add(ProfileEditLoadingEvent());
            },
            child: const Text(
              'Готово',
              style: TextStyle(
                color: Color(0xFF01FAF0),
                fontSize: 16,
                fontFamily: 'Inter',
                fontWeight: FontWeight.w400,
                height: 1.25,
              ),
            ),
          )
        ],
      ),
    );
  }
}
