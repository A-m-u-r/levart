import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';

class CityButtons extends StatelessWidget {
  final num rating;

  const CityButtons({super.key, required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        SvgPicture.asset(
          'assets/like.svg',
          height: 20,
          width: 18,
        ),
        Container(
          height: 40,
          width: 80,
          padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
          decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              color: const Color.fromARGB(25, 255, 255, 255)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${rating.toDouble()}',
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
              ),
              SvgPicture.asset(
                'assets/star.svg',
                width: 16,
                height: 16,
              )
            ],
          ),
        )
      ],
    );
  }
}
