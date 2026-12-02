// GENERATED CODE - DO NOT MODIFY BY HAND

// **************************************************************************
// AutoRouterGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

part of 'router.dart';

abstract class _$AppRouter extends RootStackRouter {
  // ignore: unused_element
  _$AppRouter({super.navigatorKey});

  @override
  final Map<String, PageFactory> pagesMap = {
    ChangePasswordRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ChangePasswordScreen(),
      );
    },
    CityRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<CityRouteArgs>(
          orElse: () => CityRouteArgs(cityId: pathParams.getInt('cityId')));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: CityPage(
          args.cityId,
          key: args.key,
        ),
      );
    },
    DetailRouteRoute.name: (routeData) {
      final args = routeData.argsAs<DetailRouteRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: DetailRouteScreen(
          key: args.key,
          routeId: args.routeId,
        ),
      );
    },
    HomeRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const HomeScreen(),
      );
    },
    LoginRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<LoginRouteArgs>(
          orElse: () => LoginRouteArgs(
                  isFromQuiz: pathParams.getBool(
                'isFromQuiz',
                false,
              )));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: LoginScreen(
          key: args.key,
          isFromQuiz: args.isFromQuiz,
        ),
      );
    },
    MapLocationsRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MapLocationsPage(),
      );
    },
    MyRoutesRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const MyRoutesScreen(),
      );
    },
    PassQuizRoute.name: (routeData) {
      final pathParams = routeData.inheritedPathParams;
      final args = routeData.argsAs<PassQuizRouteArgs>(
          orElse: () => PassQuizRouteArgs(cityId: pathParams.getInt('cityId')));
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: PassQuizPage(
          key: args.key,
          cityId: args.cityId,
        ),
      );
    },
    PlaceInfoRoute.name: (routeData) {
      final args = routeData.argsAs<PlaceInfoRouteArgs>();
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: PlaceInfoScreen(
          key: args.key,
          place: args.place,
        ),
      );
    },
    ProfileEditRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ProfileEditScreen(),
      );
    },
    ProfileRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ProfileScreen(),
      );
    },
    ReadyRoutesRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const ReadyRoutesScreen(),
      );
    },
    RegisterRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const RegisterScreen(),
      );
    },
    SplashRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const SplashScreen(),
      );
    },
    StartRoute.name: (routeData) {
      return AutoRoutePage<dynamic>(
        routeData: routeData,
        child: const StartScreen(),
      );
    },
  };
}

/// generated route for
/// [ChangePasswordScreen]
class ChangePasswordRoute extends PageRouteInfo<void> {
  const ChangePasswordRoute({List<PageRouteInfo>? children})
      : super(
          ChangePasswordRoute.name,
          initialChildren: children,
        );

  static const String name = 'ChangePasswordRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [CityPage]
class CityRoute extends PageRouteInfo<CityRouteArgs> {
  CityRoute({
    required int cityId,
    Key? key,
    List<PageRouteInfo>? children,
  }) : super(
          CityRoute.name,
          args: CityRouteArgs(
            cityId: cityId,
            key: key,
          ),
          rawPathParams: {'cityId': cityId},
          initialChildren: children,
        );

  static const String name = 'CityRoute';

  static const PageInfo<CityRouteArgs> page = PageInfo<CityRouteArgs>(name);
}

class CityRouteArgs {
  const CityRouteArgs({
    required this.cityId,
    this.key,
  });

  final int cityId;

  final Key? key;

  @override
  String toString() {
    return 'CityRouteArgs{cityId: $cityId, key: $key}';
  }
}

/// generated route for
/// [DetailRouteScreen]
class DetailRouteRoute extends PageRouteInfo<DetailRouteRouteArgs> {
  DetailRouteRoute({
    Key? key,
    required int routeId,
    List<PageRouteInfo>? children,
  }) : super(
          DetailRouteRoute.name,
          args: DetailRouteRouteArgs(
            key: key,
            routeId: routeId,
          ),
          initialChildren: children,
        );

  static const String name = 'DetailRouteRoute';

  static const PageInfo<DetailRouteRouteArgs> page =
      PageInfo<DetailRouteRouteArgs>(name);
}

class DetailRouteRouteArgs {
  const DetailRouteRouteArgs({
    this.key,
    required this.routeId,
  });

  final Key? key;

  final int routeId;

  @override
  String toString() {
    return 'DetailRouteRouteArgs{key: $key, routeId: $routeId}';
  }
}

/// generated route for
/// [HomeScreen]
class HomeRoute extends PageRouteInfo<void> {
  const HomeRoute({List<PageRouteInfo>? children})
      : super(
          HomeRoute.name,
          initialChildren: children,
        );

  static const String name = 'HomeRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [LoginScreen]
class LoginRoute extends PageRouteInfo<LoginRouteArgs> {
  LoginRoute({
    Key? key,
    bool isFromQuiz = false,
    List<PageRouteInfo>? children,
  }) : super(
          LoginRoute.name,
          args: LoginRouteArgs(
            key: key,
            isFromQuiz: isFromQuiz,
          ),
          rawPathParams: {'isFromQuiz': isFromQuiz},
          initialChildren: children,
        );

  static const String name = 'LoginRoute';

  static const PageInfo<LoginRouteArgs> page = PageInfo<LoginRouteArgs>(name);
}

class LoginRouteArgs {
  const LoginRouteArgs({
    this.key,
    this.isFromQuiz = false,
  });

  final Key? key;

  final bool isFromQuiz;

  @override
  String toString() {
    return 'LoginRouteArgs{key: $key, isFromQuiz: $isFromQuiz}';
  }
}

/// generated route for
/// [MapLocationsPage]
class MapLocationsRoute extends PageRouteInfo<void> {
  const MapLocationsRoute({List<PageRouteInfo>? children})
      : super(
          MapLocationsRoute.name,
          initialChildren: children,
        );

  static const String name = 'MapLocationsRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [MyRoutesScreen]
class MyRoutesRoute extends PageRouteInfo<void> {
  const MyRoutesRoute({List<PageRouteInfo>? children})
      : super(
          MyRoutesRoute.name,
          initialChildren: children,
        );

  static const String name = 'MyRoutesRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [PassQuizPage]
class PassQuizRoute extends PageRouteInfo<PassQuizRouteArgs> {
  PassQuizRoute({
    Key? key,
    required int cityId,
    List<PageRouteInfo>? children,
  }) : super(
          PassQuizRoute.name,
          args: PassQuizRouteArgs(
            key: key,
            cityId: cityId,
          ),
          rawPathParams: {'cityId': cityId},
          initialChildren: children,
        );

  static const String name = 'PassQuizRoute';

  static const PageInfo<PassQuizRouteArgs> page =
      PageInfo<PassQuizRouteArgs>(name);
}

class PassQuizRouteArgs {
  const PassQuizRouteArgs({
    this.key,
    required this.cityId,
  });

  final Key? key;

  final int cityId;

  @override
  String toString() {
    return 'PassQuizRouteArgs{key: $key, cityId: $cityId}';
  }
}

/// generated route for
/// [PlaceInfoScreen]
class PlaceInfoRoute extends PageRouteInfo<PlaceInfoRouteArgs> {
  PlaceInfoRoute({
    Key? key,
    required PlaceBrief place,
    List<PageRouteInfo>? children,
  }) : super(
          PlaceInfoRoute.name,
          args: PlaceInfoRouteArgs(
            key: key,
            place: place,
          ),
          initialChildren: children,
        );

  static const String name = 'PlaceInfoRoute';

  static const PageInfo<PlaceInfoRouteArgs> page =
      PageInfo<PlaceInfoRouteArgs>(name);
}

class PlaceInfoRouteArgs {
  const PlaceInfoRouteArgs({
    this.key,
    required this.place,
  });

  final Key? key;

  final PlaceBrief place;

  @override
  String toString() {
    return 'PlaceInfoRouteArgs{key: $key, place: $place}';
  }
}

/// generated route for
/// [ProfileEditScreen]
class ProfileEditRoute extends PageRouteInfo<void> {
  const ProfileEditRoute({List<PageRouteInfo>? children})
      : super(
          ProfileEditRoute.name,
          initialChildren: children,
        );

  static const String name = 'ProfileEditRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ProfileScreen]
class ProfileRoute extends PageRouteInfo<void> {
  const ProfileRoute({List<PageRouteInfo>? children})
      : super(
          ProfileRoute.name,
          initialChildren: children,
        );

  static const String name = 'ProfileRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [ReadyRoutesScreen]
class ReadyRoutesRoute extends PageRouteInfo<void> {
  const ReadyRoutesRoute({List<PageRouteInfo>? children})
      : super(
          ReadyRoutesRoute.name,
          initialChildren: children,
        );

  static const String name = 'ReadyRoutesRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [RegisterScreen]
class RegisterRoute extends PageRouteInfo<void> {
  const RegisterRoute({List<PageRouteInfo>? children})
      : super(
          RegisterRoute.name,
          initialChildren: children,
        );

  static const String name = 'RegisterRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [SplashScreen]
class SplashRoute extends PageRouteInfo<void> {
  const SplashRoute({List<PageRouteInfo>? children})
      : super(
          SplashRoute.name,
          initialChildren: children,
        );

  static const String name = 'SplashRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}

/// generated route for
/// [StartScreen]
class StartRoute extends PageRouteInfo<void> {
  const StartRoute({List<PageRouteInfo>? children})
      : super(
          StartRoute.name,
          initialChildren: children,
        );

  static const String name = 'StartRoute';

  static const PageInfo<void> page = PageInfo<void>(name);
}
