import 'package:auto_route/auto_route.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/bloc.dart';

class TitleWidget extends StatelessWidget {
  const TitleWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RouteBloc, RouteState>(builder: (context, state) {
      if (state.status == RequestStatus.success && state.route != null) {
        final route = state.route!;
        final countDays = route.oneDayRoutes.length;
        return Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 10, left: 20),
          child: Row(
            children: [
              IconButton(
                onPressed: () {
                  context.router.back();
                },
                icon: const Icon(
                  Icons.arrow_back,
                  color: Colors.white,
                ),
              ),
              Flexible(
                child: Text(
                  '${route.cityName} $countDays ${dayPlural(countDays)}',
                  textAlign: TextAlign.start,
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        );
      }

      return const SizedBox.shrink();
    });
  }
}
