import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class KeyboardHide extends StatelessWidget {
  final Widget child;

  const KeyboardHide({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Container(child: child),
    );
  }
}
