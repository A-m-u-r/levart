import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../bloc/bloc.dart';
import 'widgets/widgets.dart';

class DetailRouteView extends StatelessWidget {
  const DetailRouteView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocListener<RouteBloc, RouteState>(
      listenWhen: (previous, current) =>
          previous.editError != current.editError && current.editError != null,
      listener: (context, state) {
        ScaffoldMessenger.maybeOf(context)
            ?.showSnackBar(SnackBar(content: Text(state.editError!)));
      },
      child: Scaffold(
        body: BlocBuilder<RouteBloc, RouteState>(
          builder: (context, state) {
            if (state.status == RequestStatus.success) {
              final List<Widget> children = [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    TitleWidget(),
                    Days(),
                    ListLocations(),
                    Buttons(),
                  ],
                ),
              ];

              if (state.isGuide) {
                children.add(
                  Positioned(
                      top: 0,
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: GestureDetector(
                        onTap: () {
                          BlocProvider.of<RouteBloc>(context)
                              .add(const RouteChangeGuideEvent(false));
                        },
                      )),
                );
              }

              return SafeArea(
                child: Stack(
                  children: children,
                ),
              );
            } else if (state.status == RequestStatus.error) {
              return Center(child: Text(state.error!));
            }

            return const Center(child: CircularProgressIndicator());
          },
        ),
      ),
    );
  }
}
