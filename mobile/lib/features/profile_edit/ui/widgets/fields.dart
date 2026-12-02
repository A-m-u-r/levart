import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/features/profile_edit/bloc/bloc.dart';
import 'package:first/features/profile_edit/ui/widgets/phone_number_field.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/widgets/custom_text_field.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class Fields extends StatefulWidget {
  const Fields({super.key});

  @override
  State<Fields> createState() => _FieldsState();
}

class _FieldsState extends State<Fields> {
  late final TextEditingController _nameController;
  late final TextEditingController _surnameController;
  late final TextEditingController _cityController;

  @override
  void initState() {
    super.initState();
    _initControllers();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _surnameController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  void _initControllers() {
    final bloc = BlocProvider.of<ProfileEditBloc>(context);

    final profileState = BlocProvider.of<ProfileBloc>(context).state;
    if(profileState is ProfileSuccessState){
      final user = profileState.user;
      bloc.name = user.name ?? '';
      bloc.surname = user.surname ?? '';
      bloc.city = user.city ?? '';

      _nameController = TextEditingController();
      _nameController.text = user.name ?? '';

      _surnameController = TextEditingController();
      _surnameController.text = user.surname ?? '';

      _cityController = TextEditingController();
      _cityController.text = user.city ?? '';
    }



  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<ProfileEditBloc, ProfileEditState>(
      listener: (context, state) {
        if (state.status == RequestStatus.success) {
          BlocProvider.of<ProfileBloc>(context)
              .add(const ProfileLoadingEvent());
          context.router.back();
        }
      },
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: [
              CustomTextField(
                onChanged: (value) {
                  BlocProvider.of<ProfileEditBloc>(context).name = value;
                },
                controller: _nameController,
                label: 'Имя',
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: CustomTextField(
                  onChanged: (value) {
                    BlocProvider.of<ProfileEditBloc>(context).surname = value;
                  },
                  controller: _surnameController,
                  label: 'Фамилия',
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16.0),
                child: CustomTextField(
                  onChanged: (value) {
                    BlocProvider.of<ProfileEditBloc>(context).city = value;
                  },
                  controller: _cityController,
                  label: 'Ваш город',
                ),
              ),
              const Padding(
                  padding: EdgeInsets.only(top: 16.0),
                  child: PhoneNumberField()),
            ],
          ),
        ),
      ),
    );
  }
}
