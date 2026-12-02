import 'package:auto_route/annotations.dart';
import 'package:first/features/ready_routes/bloc/bloc.dart';
import 'package:first/features/ready_routes/ui/ready_route_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

@RoutePage()
class ReadyRoutesScreen extends StatelessWidget {
  const ReadyRoutesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ReadyRoutesBloc()..add(ReadyRoutesLoadingEvent()),
      child: const ReadyRoutesView(),
    );
  }
}
