import 'package:auto_route/auto_route.dart';
import 'package:first/app/managers/managers.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../bloc/bloc.dart';

class Interests extends StatelessWidget {
  const Interests({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<QuizBloc, QuizState>(
      builder: (context, state) {
        if (state is QuizSuccessState) {
          final interests = state.quiz.interests;

          return BlocBuilder<QuizResultBloc, QuizResultState>(
            builder: (context, state) {
              return Column(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 32, bottom: 30, left: 16),
                    child: Text(
                      'Расскажите о ваших интересах?',
                      style:
                          TextStyle(fontSize: 32, fontWeight: FontWeight.w700),
                    ),
                  ),
                  Expanded(
                    child: ListView.separated(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.symmetric(
                          vertical: 0, horizontal: 16),
                      itemCount: interests.length,
                      itemBuilder: (context, index) {
                        final item = interests[index];
                        final value = state.result.interests[item.name] ?? 0;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(
                              child: Text(
                                item.name,
                                style: Theme.of(context).textTheme.bodyMedium,
                              ),
                            ),
                            Expanded(
                              child: CustomSlider(
                                onChanged: (newValue) {
                                  context.read<QuizResultBloc>().add(
                                      QuizResultInterestEvent(MapEntry(
                                          item.name, newValue.toInt())));
                                },
                                value: value.toDouble(),
                                min: 0,
                                max: 100,
                                text: item.emoji,
                              ),
                            )
                          ],
                        );
                      },
                      separatorBuilder: (BuildContext context, int index) {
                        return const SizedBox(height: 10);
                      },
                    ),
                  ),
                  BlocConsumer<CreateRouteBloc, CreateRouteState>(
                    listener: (context, state) {
                      if (state is CreateRouteSuccessState) {
                        context.router.replace(
                          DetailRouteRoute(
                            routeId: state.route.id,
                          ),
                        );
                      }
                    },
                    builder: (context, stateRoute) {
                      final loading = stateRoute is CreateRouteLoadingState;

                      return Padding(
                          padding: const EdgeInsets.only(
                              top: 32, bottom: 32, left: 16, right: 16),
                          child: GradientButton(
                            onPressed:
                                loading ? noop : () => onGetRoute(context),
                            child: loading
                                ? const CircularProgressIndicator()
                                : const Text('получить маршрут!'),
                          ));
                    },
                  )
                ],
              );
            },
          );
        }

        return const CircularProgressIndicator();
      },
    );
  }

  onGetRoute(BuildContext context) async {
    final result = BlocProvider.of<QuizResultBloc>(context).state.result;
    bool isValid = true;
    final interests = result.interests.values;
    interests.every((element) => element == 0) ? isValid = false : true;
    if (!isValid) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Выберите хотя бы один интерес'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final token = await GetIt.I<UserManager>().getToken();
    if (token == null && context.mounted) {
      final result =
          await context.router.push<bool>(LoginRoute(isFromQuiz: true));
      if (result != true && context.mounted) {
        context.router.back();
        return;
      }
    }

    if (context.mounted) {
      BlocProvider.of<CreateRouteBloc>(context)
          .add(CreateRouteLoadingEvent(result));
    }
  }
}
