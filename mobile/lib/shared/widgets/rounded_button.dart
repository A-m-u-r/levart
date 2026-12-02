import 'package:flutter/material.dart';

class RoundedButton extends StatelessWidget {
  final Widget child;
  final VoidCallback onPressed;
  final Color color;
  final Color borderColor;
  final double? size;

  const RoundedButton(
      {super.key,
      required this.child,
      required this.onPressed,
      this.color = Colors.transparent,
      this.borderColor = Colors.white,
      this.size});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ButtonStyle(
          minimumSize: MaterialStateProperty.all<Size>(Size(
              size != null ? size! : MediaQuery.of(context).size.width - 50,
              55)),
          backgroundColor: MaterialStateProperty.all<Color>(color),
          shape: MaterialStateProperty.all<RoundedRectangleBorder>(
              RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(50),
                  side: BorderSide(color: borderColor)))),
      child: child,
    );
  }
}
