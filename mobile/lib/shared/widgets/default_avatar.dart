import 'dart:ui';

import 'package:flutter/material.dart';

class DefaultAvatar extends StatelessWidget {
  const DefaultAvatar({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
        width: 100,
        height: 100,
        decoration: ShapeDecoration(
          color: Colors.transparent,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(32),
          ),
          /*image: DecorationImage(
          image: const AssetImage('assets/default_avatar.png'),
        ),*/
        ),
        child: Stack(
          children: [
            ImageFiltered(
              imageFilter: ImageFilter.blur(
                sigmaX: 1,
                sigmaY: 1,
                tileMode: TileMode.decal,
              ),
              child: Image.asset('assets/default_avatar.png'),
            ),
            const Positioned.fill(
              child: Icon(
                Icons.camera_alt_outlined,
                size: 40,
                color: Colors.grey,
              ),
            )
          ],
        ));
  }
}
