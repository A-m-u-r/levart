import 'package:appmetrica_plugin/appmetrica_plugin.dart';
import 'package:first/app/router/router.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:get_it/get_it.dart';
import 'package:first/shared/constants/constants.dart';

class GradientButton extends StatelessWidget {
  final VoidCallback onPressed;
  final Widget child;

  const GradientButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () async {
        FocusManager.instance.primaryFocus?.unfocus();
        if (!kDebugMode && !isLocalPreview) {
          final routePath = GetIt.I<AppRouter>().current.path;
          await AppMetrica.reportEvent('Button pressed from $routePath');
        }
        onPressed();
      },
      child: Container(
        alignment: Alignment.center,
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 20),
        decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            gradient: const LinearGradient(colors: [
              Color.fromRGBO(13, 70, 123, 1),
              Color.fromRGBO(0, 255, 242, 1)
            ])),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [child],
        ),
      ),
    );
  }
}
