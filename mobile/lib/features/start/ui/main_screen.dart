import 'package:auto_route/auto_route.dart';
import 'package:first/app/router/router.dart';
import 'package:first/app/managers/user_manager.dart';
import 'package:get_it/get_it.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';

@RoutePage()
class StartScreen extends StatefulWidget {
  const StartScreen({super.key});

  @override
  State<StatefulWidget> createState() {
    return MainState();
  }
}

class MainState extends State<StartScreen> {
  final pageController = PageController();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
            image: DecorationImage(
                image: AssetImage('assets/bg_launch2.png'), fit: BoxFit.fill)),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(25, 2, 25, 5),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const Column(
                  children: [
                    Logo(),
                    Text(
                      'ДАВАЙ СОСТАВИМ  ЛУЧШЕЕ ПУТЕШЕСТВИЕ  С АЛГОРИТМОМ \nLEVART!',
                      textAlign: TextAlign.start,
                      style: TextStyle(
                        fontSize: 24,
                        fontFamily: 'Inter',
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                Padding(
                  padding: const EdgeInsets.only(bottom: 26),
                  child: GradientButton(
                    onPressed: () async {
                      final token = await GetIt.I<UserManager>().getToken();
                      if (!context.mounted) return;
                      if (token == null) {
                        context.router.replace(LoginRoute());
                      } else {
                        context.router.replace(const HomeRoute());
                      }
                    },
                    child: const Text('Далее'),
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
