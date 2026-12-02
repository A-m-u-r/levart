import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';

class Start extends StatelessWidget {
  final Function() onClick;

  const Start({super.key, required this.onClick});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(bgGradients[0]), fit: BoxFit.cover)),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 40),
        child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Ответь на несколько вопросов, а Levаrt составит идеальный маршрут!',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
              ),
              RoundedButton(
                  onPressed: onClick,
                  color: Colors.transparent,
                  borderColor: Colors.white,
                  child: Text(
                    'Начать',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ))
            ]),
      ),
    );
  }
}
