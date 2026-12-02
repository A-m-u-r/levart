import 'package:flutter/material.dart';

class PhotoPlace extends StatelessWidget {
  final String? image;

  const PhotoPlace({super.key, required this.image});

  @override
  Widget build(BuildContext context) {
    if (image == null) {
      return const SizedBox(
        height: 150,
        width: 130,
        child: Text('Нет\nфото', textAlign: TextAlign.center),
      );
    }

    return Container(
      height: 130,
      width: 110,
      alignment: Alignment.bottomLeft,
      padding: const EdgeInsets.only(left: 12, bottom: 15, right: 6),
      margin: const EdgeInsets.only(right: 15),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        image: DecorationImage(
          fit: BoxFit.cover,
          image: NetworkImage(image!),
        ),
      ),
      //child: Text(place.placeName)
    );
  }
}
