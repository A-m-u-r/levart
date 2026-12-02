import 'dart:io';
import 'package:http_parser/http_parser.dart';

import 'package:dio/dio.dart';
import 'package:first/shared/models/models.dart';
import 'package:first/shared/repositories/abstract_repository.dart';

class AuthRepository extends AbstractRepository {
  AuthRepository();

  Future<void> register(String email, String password) async {
    await dio.post(
      '/users/register',
      data: {'email': email, 'password': password},
    );
  }

  Future<AuthResult> login(String email, String password) async {
    final response = await dio.post('/token',
        data: {'username': email, 'password': password},
        options: Options(
          contentType: 'application/x-www-form-urlencoded',
        ));
    return AuthResult.fromJson(response.data);
  }

  Future<User> me() async {
    final response = await dio.get('/users/me');
    return User.fromJson(response.data);
  }

  Future<void> uploadAvatar(File image) async {
    final fileName = image.path.split('/').last;
    final mediaType = MediaType("image", "jpeg");
    final formData = FormData.fromMap({
      'file': await MultipartFile.fromFile(image.path,
          filename: fileName, contentType: mediaType),
    });
    await dio.patch('/users/me/upload-avatar', data: formData);
  }

  Future<void> updateProfile(UserUpdate userUpdate) async {
    await dio.patch('/users/me/update', data: userUpdate.toJson());
  }

  Future<void> changePassword(ChangePassword changePassword) async {
    await dio.post('/users/me/change-password', data: changePassword.toJson());
  }

  Future<void> removeProfile() async {
    await dio.delete('/users/me/delete');
  }
}
