import 'package:auto_route/auto_route.dart';
import 'package:first/app/bloc/bloc.dart';
import 'package:first/app/router/router.dart';
import 'package:first/features/place_info/bloc/bloc.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/widgets/widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'widgets/widgets.dart';


class PlaceInfoView extends StatefulWidget {
  final PlaceBrief place;

  const PlaceInfoView({
    super.key,
    required this.place,
  });

  @override
  State<PlaceInfoView> createState() => _PlaceInfoViewState();
}

class _PlaceInfoViewState extends State<PlaceInfoView> {

  bool hiddenText = true;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    mainAxisSize: MainAxisSize.max,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Photos(),
                      buildText(),
                      //...buildReviews()
                    ],
                  ),
                  buildButtonMap(),
                ],
              ),
            ),
            Positioned(
                top: 0,
                left: 10,
                child: IconButton(
                    onPressed: () {
                      context.router.back();
                    },
                    icon: const Icon(Icons.arrow_back, color: Colors.white))),
          ],
        ),
      ),
    );
  }

  Widget buildText() {
    return Padding(
      padding: const EdgeInsets.only(left: 30, top: 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              SizedBox(
                width: MediaQuery.of(context).size.width * .8,
                child: Text(
                  widget.place.name,
                  style: const TextStyle(
                      fontSize: 24, fontWeight: FontWeight.w800),
                ),
              ),
              /*Padding(
                padding: const EdgeInsets.only(left: 15),
                child: SvgPicture.asset(
                  'assets/like.svg',
                  width: 13,
                  height: 13,
                ),
              )*/
            ],
          ),
          BlocBuilder<PlaceBloc, PlaceState>(builder: (context, state) {
            if (state.status == RequestStatus.success) {
              final placeFull = state.placeFull!;

              return Text(
                '${placeFull.district}, ${placeFull.street} •',
                style:
                    const TextStyle(fontSize: 13, fontWeight: FontWeight.w400),
              );
            }
            if(state.status == RequestStatus.error){
              return const Text('error');
            }

            return const CircularProgressIndicator();
          }),
          const Padding(
            padding: EdgeInsets.only(top: 20, bottom: 10),
            child: Text(
              'О локации',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 20),
            child: GestureDetector(
              onTap: () {
                setState(() => hiddenText = !hiddenText);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeInOut,
                constraints: BoxConstraints(maxHeight: hiddenText ? 150 : 800),
                child: Text(
                  widget.place.description ?? '',
                  style: const TextStyle(
                      fontSize: 14, fontWeight: FontWeight.w400),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildButtonMap() {
    return Container(
      alignment: Alignment.center,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.only(top: 10, bottom: 10),
      decoration: BoxDecoration(
          boxShadow: hiddenText
              ? [
                  const BoxShadow(
                      color: Colors.black,
                      spreadRadius: 1,
                      blurRadius: 50,
                      offset: Offset(0, -30))
                ]
              : null),
      child: GradientButton(
          onPressed: () {
            BlocProvider.of<MapLocationsBloc>(context)
                .add(MapLocationChange(places: [widget.place]));
            context.router.push(const MapLocationsRoute());
          },
          child: const Text('Смотреть на карте')),
    );
  }

  final arr = [const ReviewCard(), const ReviewCard()];

  List<Widget> buildReviews() {
    return [
      ...arr,
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Отзывы (33)',
              style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: Color.fromRGBO(52, 73, 94, 1)),
            ),
            TextButton(
                onPressed: () {
                  setState(() {
                    //todo add fetch reviews
                    arr.addAll([const ReviewCard(), const ReviewCard()]);
                  });
                },
                child: const Text(
                  'View all',
                  style: TextStyle(color: blueColor),
                ))
          ],
        ),
      )
    ];
  }
}
