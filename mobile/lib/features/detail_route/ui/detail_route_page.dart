import 'package:auto_route/auto_route.dart';
import 'package:first/features/detail_route/bloc/bloc.dart';
import 'package:first/features/detail_route/ui/detail_route_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class DetailRouteScreen extends StatelessWidget {
  final int routeId;

  const DetailRouteScreen({super.key, required this.routeId});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => RouteBloc()..add(RouteLoadingEvent(routeId)),
      child: const DetailRouteView(),
    );
  }
}
