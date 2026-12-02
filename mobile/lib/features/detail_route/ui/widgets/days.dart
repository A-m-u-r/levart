import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../bloc/bloc.dart';

class Days extends StatelessWidget {
  const Days({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RouteBloc, RouteState>(
      builder: (context, state) {
        final route = state.route;
        if (state.status == RequestStatus.success && route != null) {
          return Padding(
            padding: const EdgeInsets.only(left: 20, bottom: 10, top: 10),
            child: SizedBox(
              height: 35,
              child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: route.oneDayRoutes.length,
                  itemBuilder: (context, i) {
                    final currentDay = state.currentDay; //_pageController.page?.toInt() ?? 0;
                    final active = i == currentDay;
                    return GestureDetector(
                      child: Container(
                        margin: const EdgeInsets.only(right: 6),
                        padding: EdgeInsets.symmetric(
                            horizontal: active ? 11 : 8, vertical: 3),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                            border: Border.all(color: Colors.white),
                            borderRadius: BorderRadius.circular(32)),
                        child: Text(
                          '${i + 1} ${active ? 'день' : ''}',
                          textAlign: TextAlign.center,
                          style: const TextStyle(
                              fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                      ),
                      onTap: () async {
                        /*await _pageController.animateToPage(i,
                            duration: const Duration(milliseconds: 350),
                            curve: Curves.easeInOut);*/
                        //setState(() {});
                        //widget.changeDay(i);
                        BlocProvider.of<RouteBloc>(context).add(RouteChangeDayEvent(i));
                      },
                    );
                  }),
            ),
          );
        }
        return const SizedBox.shrink();
      },
    );
  }
}
