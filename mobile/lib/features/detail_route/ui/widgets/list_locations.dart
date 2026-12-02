import 'package:first/features/detail_route/bloc/bloc.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets.dart';

class ListLocations extends StatefulWidget {
  const ListLocations({super.key});

  @override
  State<ListLocations> createState() => _ListLocationsState();
}

class _ListLocationsState extends State<ListLocations> {
  late final PageController _pageController;

  @override
  void initState() {
    _pageController = PageController();
    super.initState();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RouteBloc, RouteState>(
      listenWhen: (prev, curr) {
        return prev.currentDay != curr.currentDay;
      },
      listener: (context, state) {
        _pageController.animateToPage(
          state.currentDay,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
      },
      builder: (context, state) {
        if (state.status == RequestStatus.success) {
          final route = state.route!;
          return Expanded(
            child: PageView.builder(
                controller: _pageController,
                itemCount: route.oneDayRoutes.length,
                physics: const NeverScrollableScrollPhysics(),
                itemBuilder: (context, dayIndex) {
                  final countPlaces =
                      route.oneDayRoutes[dayIndex].places.length;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: ListView.builder(
                        physics: state.isGuide
                            ? const NeverScrollableScrollPhysics()
                            : const BouncingScrollPhysics(),
                        itemCount: countPlaces,
                        itemBuilder: (context, placeIndex) {
                          final listRoute = route.oneDayRoutes[dayIndex];

                          final place = listRoute.places[placeIndex];
                          final isLoading = state.loadingPlaceId == place.id;
                          if (isLoading) {
                            return const SizedBox(
                              height: 168,
                              child: Center(
                                child: CircularProgressIndicator(),
                              ),
                            );
                          }

                          return PlaceCard(
                            place: place,
                            dayIndex: dayIndex,
                            placeIndex: placeIndex,
                          );
                        }),
                  );
                }),
          );
        }
        return const Center(
          child: CircularProgressIndicator(),
        );
      },
    );
  }
}
