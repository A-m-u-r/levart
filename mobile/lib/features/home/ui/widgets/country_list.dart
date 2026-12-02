import 'package:first/shared/models/country/country.dart';
import 'package:flutter/material.dart';

import 'widgets.dart';

final countries = [
  const Country(id: 1, title: 'Россия', image: 'russia.png', isActive: true),
  const Country(id: 2, title: 'China', image: 'china.png', isActive: false),
  const Country(id: 3, title: 'Autralia', image: 'australia.png', isActive: false),
];

class CountryList extends StatelessWidget {
  const CountryList({super.key});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 19),
      child: Column(
        children: [
          const SizedBox(
            width: double.infinity,
            child: Text(
              'Страны',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.start,
            ),
          ),
          Container(
            padding: const EdgeInsets.only(bottom: 46, top: 32),
            height: 185,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              physics: const BouncingScrollPhysics(),
              itemCount: countries.length,
              itemBuilder: (context, index) {
                final country = countries[index];
                return CountryCard(country: country);
              },
            ),
          )
        ],
      ),
    );

  }
}
