import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class MapBottomBar extends StatelessWidget {
  final VoidCallback onCenter;

  const MapBottomBar({super.key, required this.onCenter});

  @override
  Widget build(BuildContext context) {
    return Positioned(
        bottom: 24,
        left: 0,
        right: 0,
        child: Container(
          margin: const EdgeInsets.only(left: 25, right: 25),
          padding: const EdgeInsets.symmetric(vertical: 3, horizontal: 24),
          decoration: ShapeDecoration(
            gradient: const LinearGradient(
              begin: Alignment(1.00, 0.00),
              end: Alignment(-1, 0),
              colors: [Color(0xFF032C4F), Color(0xFF032C4F)],
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(50),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                onPressed: () {
                  context.router.back();
                },
                icon: SvgPicture.asset('assets/undo.svg'),
              ),
              IconButton(
                onPressed: onCenter,
                icon: SvgPicture.asset('assets/pin.svg'),
              ),
              /*IconButton(
                onPressed: () {},
                icon: SvgPicture.asset('assets/tag.svg'),
              )*/
            ],
          ),
        ));
  }
}
