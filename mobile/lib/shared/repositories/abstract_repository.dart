import 'package:dio/dio.dart';
import 'package:get_it/get_it.dart';

abstract class AbstractRepository {
  late final Dio dio;

  AbstractRepository() {
    dio = GetIt.I<Dio>();
  }
}
