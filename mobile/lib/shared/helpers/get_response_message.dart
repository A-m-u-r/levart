import 'package:dio/dio.dart';

String getResponseMessage(Object error){
  if(error is DioException){
    if(error.response != null){
      return error.response!.data['errors'][0]['error_message'];
    }
    return 'Ошибка сети';
  }

  return 'Неизвестная ошибка';
}