import 'package:auto_route/auto_route.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/extensions.dart';
import 'package:first/shared/helpers/helpers.dart';
import 'package:first/shared/models/models.dart';
import 'package:flutter/material.dart';

class RouteCard extends StatelessWidget {
  final ShortRoute route;

  const RouteCard({super.key, required this.route});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        context.router.push(DetailRouteRoute(routeId: route.id));
      },
      child: Container(
        height: 150,
        margin: const EdgeInsets.only(top: 16),
        padding: const EdgeInsets.only(left: 16, bottom: 16),
        decoration: ShapeDecoration(
          shadows: const [
            BoxShadow(
              color: Colors.black,
              blurRadius: 50,
              offset: Offset(0, -10),
              spreadRadius: 1,
            )
          ],
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(20)),
          ),
          color: route.background == null
              ? const Color(0xFF0D467B)
              : HexColor.fromHex(route.background!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              route.createdAt == null
                  ? route.cityName
                  : '${route.cityName} ${formatDate(route.createdAt!)}',
              maxLines: 1,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ],
        ),
      ),
    );
  }
}
