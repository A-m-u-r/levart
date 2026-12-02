import 'package:first/features/ready_routes/ui/widgets/route_card.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/bloc.dart';

class ListRoutes extends StatelessWidget {
  const ListRoutes({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ReadyRoutesBloc, ReadyRoutesState>(
      builder: (context, state) {
        if (state.status == RequestStatus.success) {
          if (state.routes.isEmpty) {
            return const Expanded(
              child: Center(child: Text('Готовых маршрутов пока нет')),
            );
          }
          return Expanded(
            child: ListView.builder(
                  padding:
                      const EdgeInsets.only(bottom: 150, left: 24, right: 24),
                  shrinkWrap: true,
                  itemCount: state.routes.length,
                  itemBuilder: (context, i) {
                    final route = state.routes[i];
                    return RouteCard(route: route);
                  },
            ),
          );
        } else if (state.status == RequestStatus.loading) {
          return const Expanded(
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }
        return const Center(child: Text('Error'));
      },
    );
  }
}
