import 'package:flutter/material.dart';

class ProgressBar extends StatelessWidget {
  final int allCount;
  final int current;

  const ProgressBar({super.key, required this.allCount, required this.current});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
        height: 10,
        child: Padding(
          padding: const EdgeInsets.only(left: 15, right: 15, top: 5),
          child: Row(children: [
            ...List.generate(allCount, (index) => index).map<Widget>((e) {
              if (current == 0) {
                return const SizedBox.shrink();
              }
              return Expanded(
                child: Container(
                  height: 2,
                  width: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 5),
                  decoration: BoxDecoration(
                      color: current > e
                          ? Colors.white
                          : const Color.fromRGBO(84, 84, 84, 1)),
                ),
              );
            })
          ]),
        ));
  }
}
