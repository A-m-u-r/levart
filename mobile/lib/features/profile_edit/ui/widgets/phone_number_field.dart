import 'package:first/app/bloc/bloc.dart';
import 'package:first/features/profile_edit/bloc/bloc.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class PhoneNumberField extends StatefulWidget {
  const PhoneNumberField({super.key});

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  late final TextEditingController _phoneController;

  @override
  void initState() {
    super.initState();
    _phoneController = TextEditingController();
    final state = BlocProvider.of<ProfileBloc>(context).state;
    if (state is ProfileSuccessState) {
      final user = state.user;
      if (user.phone != null) {
        if (user.phone!.startsWith('+7')) {
          _phoneController.text = user.phone?.substring(2) ?? '';
        } else {
          _phoneController.text = user.phone ?? '';
        }
      }
    }
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return CustomTextField(
      controller: _phoneController,
      onChanged: (value) {
        BlocProvider.of<ProfileEditBloc>(context).phone = value;
      },
      keyboardType: TextInputType.number,
      autofillHints: const [AutofillHints.telephoneNumber],
      inputFormatters: [
        FilteringTextInputFormatter.digitsOnly,
        LengthLimitingTextInputFormatter(10),
      ],
      decoration: const InputDecoration(
        contentPadding: EdgeInsets.only(bottom: 2),
        hintText: '999 88 88 888',
        hintStyle: TextStyle(
          color: Color(0xFF7C838D),
          fontSize: 16,
        ),
      ),
      prefixWidget: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            '+7',
            style: TextStyle(
              color: Color(0xFF7C838D),
              fontSize: 16,
              fontFamily: 'Inter',
              fontWeight: FontWeight.w400,
              letterSpacing: 0.30,
            ),
          ),
          IconButton(
            onPressed: () {},
            icon: const Icon(
              Icons.keyboard_arrow_down,
            ),
          )
        ],
      ),
      label: 'Номер телефона',
    );
  }
}
