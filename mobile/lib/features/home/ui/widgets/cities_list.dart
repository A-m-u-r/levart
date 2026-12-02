import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/bloc.dart';
import 'city_card.dart';

class CitiesList extends StatefulWidget {
  const CitiesList({super.key});

  @override
  State<CitiesList> createState() => _CitiesListState();
}

class _CitiesListState extends State<CitiesList> {
  late final PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(viewportFraction: 0.7);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CityListBloc, CityListState>(builder: (context, state) {
      if (state is LoadedStateCityList) {
        if (state.cities.isEmpty) {
          return const Expanded(child: Center(child: Text('Городов пока нет')));
        }
        final currentPage = BlocProvider.of<CityListBloc>(context).currentPage;
        return Flexible(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Padding(
                  padding: EdgeInsets.only(bottom: 22, left: 20),
                  child: Text(
                    'Доступные города',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
                    textAlign: TextAlign.start,
                  )),
              Flexible(
                child: PageView.builder(
                  itemCount: state.cities.length,
                  scrollDirection: Axis.horizontal,
                  physics: const BouncingScrollPhysics(),
                  controller: _pageController,
                  onPageChanged: (index) {
                    BlocProvider.of<CityListBloc>(context).currentPage = index;
                  },
                  itemBuilder: (context, index) {
                    final active = currentPage == index;
                    return CityCard(
                        rating: 4.6, city: state.cities[index], active: active);
                  },
                ),
              )
            ],
          ),
        );
      } else if (state is FailureStateCityList) {
        return const Expanded(child: Center(child: Text('Не удалось загрузить города. Попробуйте позже.')));
      } else {
        return const Expanded(
            child: Center(child: CircularProgressIndicator()));
      }
    });
  }
}
