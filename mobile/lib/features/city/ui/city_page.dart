import 'package:auto_route/auto_route.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:first/app/router/router.dart';
import 'package:first/features/city/bloc/city_bloc.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/widgets/gradient_button.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class CityPage extends StatelessWidget {
  final int cityId;

  const CityPage(@PathParam('cityId') this.cityId, {super.key});

  void onTap(BuildContext context, int cityId) {
    context.router.replace(PassQuizRoute(cityId: cityId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CityBloc()..add(CityLoadingEvent(cityId)),
      child: Scaffold(
        body: SafeArea(
          child: BlocBuilder<CityBloc, CityState>(
            builder: (context, state) {
              if (state is CityLoadedState) {
                return Container(
                  decoration: BoxDecoration(
                    image: DecorationImage(
                        fit: BoxFit.cover,
                        image: CachedNetworkImageProvider(
                            '$baseUrl/${state.city.backgroundPath}')),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                          padding: EdgeInsets.only(top: 20, left: 20),
                          child: BackButton(color: Colors.white)),
                      Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Padding(
                            padding:
                                const EdgeInsets.only(left: 30, bottom: 10),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  state.city.name,
                                  textAlign: TextAlign.start,
                                  style: const TextStyle(
                                      fontSize: 32,
                                      fontWeight: FontWeight.w800),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(top: 12),
                                  child: Text(
                                    state.city.description,
                                    style: const TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.w400),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(
                                bottom: 8, top: 55, left: 20, right: 20),
                            child: GradientButton(
                                onPressed: () => onTap(context, state.city.id),
                                child: const Text('Получить маршрут!')),
                          ),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 20),
                            child: TextButton(
                              onPressed: () =>
                                  context.router.push(const ReadyRoutesRoute()),
                              child: const Text('Готовые подборки мест'),
                            ),
                          )
                        ],
                      ),
                    ],
                  ),
                );
              } else if (state is CityFailureState) {
                return Text(state.message);
              }

              return const Center(child: CircularProgressIndicator());
            },
          ),
        ),
      ),
    );
  }
}
