import 'package:dio/dio.dart';
import 'package:first/app/api/interceptors/token_interceptor.dart';
import 'package:first/app/router/router.dart';
import 'package:first/shared/constants/constants.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_config_plus/flutter_config_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:talker/talker.dart';
import 'package:talker_bloc_logger/talker_bloc_logger.dart';
import 'package:talker_dio_logger/talker_dio_logger.dart';

import '../shared/contollers/controllers.dart';
import '../shared/repositories/repositories.dart';
import 'managers/managers.dart';



Future<void> initializeDependencies() async {
  await FlutterConfigPlus.loadEnvVariables();

  const storage = FlutterSecureStorage(
      aOptions: AndroidOptions(encryptedSharedPreferences: true));

  GetIt.I.registerSingleton(storage);
  GetIt.I.registerSingleton(UserManager());
  GetIt.I.registerSingleton(Talker());

  final dio = Dio(
    BaseOptions(
      baseUrl: baseUrl,
      validateStatus: (status) {
        if (status != null && status >= 400) {
          return false;
        }
        return true;
      },
    ),
  )
    ..interceptors.add(TokenInterceptor())
    ..interceptors.add(TalkerDioLogger());
  Bloc.observer = TalkerBlocObserver();



  final appRouter = AppRouter();
  GetIt.I.registerSingleton(appRouter);

  GetIt.I.registerSingleton(dio);

  GetIt.I.registerSingleton(AuthRepository());
  GetIt.I.registerSingleton(CountryRepository());
  GetIt.I.registerSingleton(CityRepository());
  GetIt.I.registerSingleton(QuizRepository());
  GetIt.I.registerSingleton(GeoController());
  GetIt.I.registerSingleton(RouteRepository());
  GetIt.I.registerSingleton(PlaceRepository());
  GetIt.I.registerSingleton(ReadyRouteRepository());
}
