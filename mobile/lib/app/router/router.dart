import 'package:auto_route/auto_route.dart';
import 'package:flutter/foundation.dart';

import 'package:first/features/change_password/ui/change_password_screen.dart';
import 'package:first/features/city/ui/city_page.dart';
import 'package:first/features/detail_route/ui/detail_route_page.dart';
import 'package:first/features/home/ui/home_screen.dart';
import 'package:first/features/login/ui/login_screen.dart';
import 'package:first/features/map_locations/ui/map_locations_page.dart';
import 'package:first/features/my_routes/ui/my_routes_screen.dart';
import 'package:first/features/place_info/ui/place_info_screen.dart';
import 'package:first/features/profile/ui/profile_screen.dart';
import 'package:first/features/profile_edit/ui/profile_edit_screen.dart';
import 'package:first/features/ready_routes/ui/ready_route_screen.dart';
import 'package:first/features/register/ui/register_screen.dart';
import 'package:first/features/splash/ui/splash_screen.dart';
import 'package:first/features/start/ui/main_screen.dart';
import 'package:first/features/pass_quiz/ui/pass_quiz.dart';
import 'package:first/shared/models/models.dart';

part 'router.gr.dart';

@AutoRouterConfig()
class AppRouter extends _$AppRouter {
  @override
  List<AutoRoute> get routes => [
        AutoRoute(page: SplashRoute.page, path: '/', initial: true),
        AutoRoute(page: RegisterRoute.page, path: '/register'),
        AutoRoute(page: LoginRoute.page, path: '/login'),
        AutoRoute(page: StartRoute.page, path: '/main'),
        AutoRoute(page: HomeRoute.page, path: '/available-cities'),
        AutoRoute(page: CityRoute.page, path: '/city/:cityId'),
        AutoRoute(page: PassQuizRoute.page, path: '/pass-quiz'),
        AutoRoute(page: DetailRouteRoute.page, path: '/detail-route/:routeId'),
        AutoRoute(
          page: MapLocationsRoute.page,
          path: '/map-locations/:routeId',
        ),
        AutoRoute(page: PlaceInfoRoute.page, path: '/location'),
        AutoRoute(page: MyRoutesRoute.page, path: '/my-routes'),
        AutoRoute(page: ProfileRoute.page, path: '/profile'),
        AutoRoute(page: ProfileEditRoute.page, path: '/profile-edit'),
        AutoRoute(page: ChangePasswordRoute.page, path: '/change-password'),
        AutoRoute(page: ReadyRoutesRoute.page, path: '/ready-route'),
      ];
}
