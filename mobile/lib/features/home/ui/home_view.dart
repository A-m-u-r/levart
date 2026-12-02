import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/app/router/router.dart';
import 'package:first/features/home/bloc/bloc.dart';
import 'package:first/features/home/ui/widgets/widgets.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  @override
  void initState() {
    super.initState();
    BlocProvider.of<ProfileBloc>(context).add(const ProfileLoadingEvent());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            const Positioned(
              top: 10,
              right: 20,
              child: AvatarButton(),
            ),
            Column(
              children: [
                const Logo(),
                const CountryList(),
                const CitiesList(),
                buildButton()
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget buildButton() {
    return Padding(
      padding: const EdgeInsets.only(top: 20, bottom: 27, left: 20, right: 20),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 16),
            child: GradientButton(
                onPressed: onPressNext,
                child: const Text('Далее')),
          ),
        ],
      ),
    );
  }

  onPressNext() async {
    final cityState =
        BlocProvider.of<CityListBloc>(context).state;
    if (cityState is LoadedStateCityList) {
      final currentPage = BlocProvider.of<CityListBloc>(context).currentPage;
      if (currentPage < 0 || currentPage >= cityState.cities.length) return;
      final city = cityState.cities[currentPage];
      context.router.push(CityRoute(cityId: city.id));
    }
  }
}
