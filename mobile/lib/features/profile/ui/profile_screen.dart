import 'package:auto_route/auto_route.dart';
import 'package:first/features/profile/ui/widgets/widgets.dart';
import 'package:first/shared/widgets/button_back.dart';
import 'package:flutter/material.dart';

@RoutePage()
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 32),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [ProfileInfo(), Buttons()],
              ),
            ),
            Positioned(
              top: 16,
              left: 20,
              child: ButtonBack(),
            ),
          ],
        ),
      ),
    );
  }
}
