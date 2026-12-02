import 'package:auto_route/auto_route.dart';
import 'package:first/features/place_info/ui/place_info_view.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bloc.dart';

@RoutePage()
class PlaceInfoScreen extends StatelessWidget {
  final PlaceBrief place;

  const PlaceInfoScreen({super.key, required this.place});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          PlaceBloc()..add(PlaceLoadingEvent(placeId: place.id)),
      child: PlaceInfoView(
        place: place,
      ),
    );
  }
}
