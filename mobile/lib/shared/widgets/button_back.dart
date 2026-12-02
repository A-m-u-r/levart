import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class ButtonBack extends StatelessWidget {
  const ButtonBack({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).pop();
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: const ShapeDecoration(
          color: Color(0xFFF6F6F8),
          shape: OvalBorder(),
        ),
        child: SvgPicture.asset('assets/back_arrow.svg'),
      ),
    );
  }
}
