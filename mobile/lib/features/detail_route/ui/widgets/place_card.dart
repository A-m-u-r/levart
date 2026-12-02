import 'package:auto_route/auto_route.dart';
import 'package:first/app/router/router.dart';
import 'package:first/features/detail_route/bloc/route/route_bloc.dart';
import 'package:first/features/detail_route/ui/widgets/guide_widget.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'photo_place.dart';

class PlaceCard extends StatelessWidget {
  final PlaceBrief place;
  final int dayIndex;
  final int placeIndex;

  const PlaceCard({
    super.key,
    required this.place,
    required this.dayIndex,
    required this.placeIndex,
  });

  @override
  Widget build(BuildContext context) {
    final screenWidth = MediaQuery.of(context).size.width;

    return BlocBuilder<RouteBloc, RouteState>(
      buildWhen: (prev, curr) {
        return prev.isGuide != curr.isGuide ||
            prev.loadingPlaceId != curr.loadingPlaceId ||
            prev.route != curr.route;
      },
      builder: (context, state) {
        final widget = Dismissible(
          key: Key('${place.id}'),
          direction: state.isGuide
              ? DismissDirection.none
              : DismissDirection.endToStart,
          confirmDismiss: (_) async {
            if (state.loadingPlaceId == -1) {
              BlocProvider.of<RouteBloc>(context).add(RouteUpdateLocationEvent(
                locationId: place.id,
                dayIndex: dayIndex,
                placeIndex: placeIndex,
              ));
            }
            return false;
          },
          child: GestureDetector(
            onTap: () {
              context.router.push(PlaceInfoRoute(place: place));
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  PhotoPlace(image: place.mainImage),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SizedBox(
                            width: screenWidth * 0.45,
                            child: Text(
                              place.name,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 2,
                              style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                      Container(
                        constraints: BoxConstraints(maxWidth: screenWidth / 2),
                        padding: const EdgeInsets.only(bottom: 5, top: 14),
                        child: Text(
                          place.description ?? '',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.start,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 4,
                        ),
                      ),
                    ],
                  )
                ],
              ),
            ),
          ),
        );

        if (state.isGuide && placeIndex == 0) {
          return Stack(
            children: [
              widget,
              const GuideWidget(),
            ],
          );
        }

        return widget;
      },
    );
  }
}
