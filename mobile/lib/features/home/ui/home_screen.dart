import 'package:auto_route/auto_route.dart';
import 'package:first/features/home/bloc/bloc.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'home_view.dart';

@RoutePage()
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(
            create: (context) => CityListBloc()..add(CityListLoadEvent())),
        BlocProvider(
            create: (context) =>
                CountriesListBloc()..add(CountriesListLoadingEvent())),
      ],
      child: const HomeView(),
    );
  }
}
