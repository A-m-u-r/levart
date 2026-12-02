import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class GuideWidget extends StatelessWidget {
  const GuideWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Positioned(
      top: 0,
      child: Container(
        decoration: const BoxDecoration(
          boxShadow: [
            BoxShadow(
                color: Colors.black,
                spreadRadius: 1,
                blurRadius: 200,
                offset: Offset(0, -10),
                blurStyle: BlurStyle.inner)
          ],
        ),
        width: MediaQuery.of(context).size.width,
        height: 150,
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Свайпни, чтобы\n изменить локацию',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: SvgPicture.asset('assets/brackets.svg'),
              )
            ],
          ),
        ),
      ),
    );
  }
}
