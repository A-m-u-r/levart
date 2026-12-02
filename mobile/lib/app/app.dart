import 'package:first/app/bloc/bloc.dart';
import 'package:first/app/router/router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:talker_flutter/talker_flutter.dart';

import 'theme/theme.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => MapLocationsBloc()),
        BlocProvider(create: (context) => MyRoutesBloc()),
        BlocProvider(create: (context) => ProfileBloc()),
      ],
      child: MaterialApp.router(
        title: 'Levart app',
        theme: darkTheme,
        debugShowCheckedModeBanner: false,
        routerConfig: GetIt.I<AppRouter>().config(
            navigatorObservers: () => [
                  TalkerRouteObserver(GetIt.I<Talker>()),
                ]),
      ),
    );
  }
}
