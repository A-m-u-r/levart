import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../shared/constants/constants.dart';
import '../../bloc/bloc.dart';

class NumDays extends StatefulWidget {
  final Function onClick;
  final String title;

  const NumDays({super.key, required this.onClick, required this.title});

  @override
  State<NumDays> createState() => _NumDaysState();
}

class _NumDaysState extends State<NumDays> {
  final TextEditingController _textEditingController = TextEditingController();

  @override
  void dispose() {
    _textEditingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 40),
      decoration: BoxDecoration(
          image: DecorationImage(
              image: AssetImage(bgGradients[0]), fit: BoxFit.fill)),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            widget.title,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700),
          ),
          Column(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                  margin:
                      const EdgeInsets.symmetric(vertical: 0, horizontal: 20),
                  decoration: BoxDecoration(
                      border: Border.all(color: Colors.white),
                      borderRadius: BorderRadius.circular(32)),
                  child: Center(
                    child: BlocListener<QuizResultBloc, QuizResultState>(
                      listener: (context, state) {
                        if (state.result.numDays !=
                            int.tryParse(_textEditingController.text)) {
                          _textEditingController.text =
                              state.result.numDays.toString();
                        }
                      },
                      child: TextFormField(
                          controller: _textEditingController,
                          decoration: const InputDecoration(
                            hintText: 'от 1 до 30 дней',
                            hintStyle: TextStyle(color: Colors.grey),
                            border: InputBorder.none,
                          ),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                            color: Colors.white,
                          ),
                          textAlign: TextAlign.center,
                          inputFormatters: const [
                            //FilteringTextInputFormatter.allow(RegExp('[0-9]+')),
                            //NumRangeFormatter(maxValue: 30, minValue: 1)
                          ],
                          onChanged: (value) {
                            try {
                              final digit = int.tryParse(value);
                              if (digit != null && digit >= 1 && digit <= 30) {
                                context
                                    .read<QuizResultBloc>()
                                    .add(QuizResultNumDaysEvent(digit));
                              }
                            } catch (e) {
                              return;
                            }
                          },
                          keyboardType: const TextInputType.numberWithOptions(
                              decimal: true)),
                    ),
                  )),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 17),
                child: RoundedButton(
                    onPressed: () {
                      final numDays = BlocProvider.of<QuizResultBloc>(context)
                          .state
                          .result
                          .numDays;
                      if (numDays < 1 || numDays > 30) {
                        return;
                      }
                      FocusManager.instance.primaryFocus?.unfocus();
                      widget.onClick();
                    },
                    color: Colors.transparent,
                    borderColor: Colors.white,
                    child: Text(
                      'Дальше',
                      style: Theme.of(context).textTheme.bodySmall,
                    )),
              )
            ],
          ),
        ],
      ),
    );
  }
}
