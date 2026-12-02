import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/features/my_routes/ui/widgets/list_my_routes.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/header.dart';

@RoutePage()
class MyRoutesScreen extends StatefulWidget {
  const MyRoutesScreen({super.key});

  @override
  State<MyRoutesScreen> createState() => _MyRoutesScreenState();
}

class _MyRoutesScreenState extends State<MyRoutesScreen> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<MyRoutesBloc>(context).add(const MyRoutesLoadingEvent());
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: SafeArea(
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [Header(), ListMyRoutes()])),
    );
  }
}
