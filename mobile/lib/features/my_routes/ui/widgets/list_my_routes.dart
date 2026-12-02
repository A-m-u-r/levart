import 'package:first/app/bloc/bloc.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'route_card.dart';

class ListMyRoutes extends StatelessWidget {
  const ListMyRoutes({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MyRoutesBloc, MyRoutesState>(
      builder: (context, state) {
        if (state.status == RequestStatus.success) {
          if(state.routes.isEmpty){
            return const Expanded(
              child: Center(
                child: Text('Нет маршрутов'),
              )
            );
          }

          return Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.only(top: 16, left: 16, right: 16),
              shrinkWrap: true,
              itemCount: state.routes.length,
              itemBuilder: (context, index) {
                final route = state.routes[index];
                return RouteCard(route: route);
              },
            ),
          );
        } else if (state.status == RequestStatus.error) {
          return Center(child: Text(state.error!));
        }
        return const Expanded(
          child: Center(
            child: CircularProgressIndicator(),
          ),
        );
      },
    );
  }
}
