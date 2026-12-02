import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/map_locations/map_locations_bloc.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/router/router.dart';
import '../../bloc/bloc.dart';

class Buttons extends StatelessWidget {
  const Buttons({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          decoration: const BoxDecoration(boxShadow: [
            BoxShadow(
                color: Colors.black,
                spreadRadius: 5,
                blurRadius: 30,
                offset: Offset(10, -20))
          ]),
        ),
        Center(
          child: Padding(
            padding:
                const EdgeInsets.only(top: 12, bottom: 30, left: 20, right: 20),
            child: GradientButton(
                child: const Text('Смотреть на карте'),
                onPressed: () {
                  final state = BlocProvider.of<RouteBloc>(context).state;
                  if (state.status != RequestStatus.success) {
                    return;
                  }
                  final day =
                      BlocProvider.of<RouteBloc>(context).state.currentDay;
                  if (state.route == null ||
                      day >= state.route!.oneDayRoutes.length) {
                    return;
                  }
                  final oneDayRoute = state.route!.oneDayRoutes[day];
                  BlocProvider.of<MapLocationsBloc>(context)
                      .add(MapLocationChange(places: oneDayRoute.places));
                  context.router.push(const MapLocationsRoute());
                }),
          ),
        ),
      ],
    );
  }
}
