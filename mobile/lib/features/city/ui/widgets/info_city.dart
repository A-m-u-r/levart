import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

class InfoCity extends StatelessWidget {
  const InfoCity({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height / 1.85,
      margin: const EdgeInsets.only(left: 10),
      padding: const EdgeInsets.fromLTRB(21, 16, 31, 16),
      width: MediaQuery.of(context).size.width - 30,
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Color.fromRGBO(11, 73, 128, .2),
                offset: Offset(0, 8),
                blurRadius: 40,
                spreadRadius: 10)
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ...buildDescription(),
          ...buildPhoto(),
          ...buildInteresting()
        ],
      ),
    );
  }

  List<Widget> buildDescription() {
    return <Widget>[
      const Text(
        'О городе',
        style: TextStyle(
            color: Color.fromRGBO(4, 44, 80, 1),
            fontWeight: FontWeight.w700,
            fontSize: 18),
      ),
      const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Text(
          'Тюмень – современный центр Тюменской области, который является самым комфортным для жизни среди городов с высоким показателем «индекса счастья». Первый город Сибири с уникальным историческим наследием',
          style: TextStyle(
              color: Color.fromRGBO(4, 44, 80, .8),
              fontWeight: FontWeight.w400,
              fontSize: 14),
        ),
      )
    ];
  }

  List<Widget> buildPhoto() {
    return <Widget>[
      const Text('Фото',
          style: TextStyle(
              color: Color.fromRGBO(4, 44, 80, 1),
              fontWeight: FontWeight.w700,
              fontSize: 18)),
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: SizedBox(
          height: 50,
          child: ListView.builder(
              physics: const NeverScrollableScrollPhysics(),
              scrollDirection: Axis.horizontal,
              itemCount: 5,
              itemBuilder: (context, index) {
                return Container(
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                      color: Colors.grey,
                      borderRadius: BorderRadius.circular(12)),
                  width: 50,
                  height: 50,
                  child: const Center(
                      child: Text(
                    '+20',
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w100,
                        color: Color.fromRGBO(4, 44, 80, 1)),
                  )),
                );
              }),
        ),
      )
    ];
  }

  List<Widget> buildInteresting() {
    return <Widget>[
      const Text('Интересное',
          style: TextStyle(
              color: Color.fromRGBO(4, 44, 80, 1),
              fontWeight: FontWeight.w700,
              fontSize: 18)),
      Expanded(
        child: GridView.builder(
            physics: const BouncingScrollPhysics(),
            itemCount: 5,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 40),
            itemBuilder: (context, index) {
              return Container(
                alignment: Alignment.center,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(right: 4),
                      child: SvgPicture.asset(
                        'assets/check_mark.svg',
                        height: 13,
                        width: 13,
                      ),
                    ),
                    const Text(
                      'Набережная',
                      style: TextStyle(
                          color: Color.fromRGBO(4, 44, 80, 1),
                          fontSize: 14,
                          fontWeight: FontWeight.w400),
                    ),
                  ],
                ),
              );
            }),
      )
    ];
  }
}
