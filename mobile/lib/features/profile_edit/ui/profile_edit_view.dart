import 'package:first/features/profile_edit/ui/widgets/Header.dart';
import 'package:first/features/profile_edit/ui/widgets/fields.dart';
import 'package:first/features/profile_edit/ui/widgets/picked_avatar.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';

class ProfileEditView extends StatelessWidget {
  const ProfileEditView({super.key});

  @override
  Widget build(BuildContext context) {
    return const KeyboardHide(
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Column(
              children: [
                Header(),
                PickedAvatar(),
                Fields(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
