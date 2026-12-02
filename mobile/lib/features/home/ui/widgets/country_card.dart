import 'package:first/shared/models/country/country.dart';
import 'package:flutter/material.dart';

class CountryCard extends StatelessWidget {
  final Country country;

  const CountryCard({super.key, required this.country});

  @override
  Widget build(BuildContext context) {
    final children = [
      Stack(
        children: [
          Image.asset(
            'assets/${country.image}',
            height: 50,
            width: 100,
            color: country.isActive
                ? Colors.white
                : const Color.fromRGBO(39, 39, 39, 1),
          ),
          if (!country.isActive)
            const Positioned(
              top: 0,
              left: 0,
              right: 0,
              bottom: 0,
              child: Icon(Icons.lock, color: Colors.white),
            )
        ],
      ),
      Padding(
        padding: const EdgeInsets.only(top: 15),
        child: Text(
          country.title,
          style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 24),
        ),
      )
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15),
      child: Column(
        children: children,
      ),
    );
  }
}
