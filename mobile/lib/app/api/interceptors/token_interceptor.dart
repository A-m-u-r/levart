import 'package:dio/dio.dart';
import 'package:first/app/managers/user_manager.dart';
import 'package:get_it/get_it.dart';

class TokenInterceptor extends Interceptor {
  late final UserManager _manager;

  TokenInterceptor(){
    _manager = GetIt.I<UserManager>();
  }

  @override
  void onRequest(
      RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _manager.getToken();
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }

    return handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if(err.response?.statusCode == 401){
      _manager.logout();
    }
    return handler.next(err);
  }
}
