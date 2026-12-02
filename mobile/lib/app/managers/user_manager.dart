import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';

class UserManager {
  late final FlutterSecureStorage _storage;
  late final String token;
  final String _key = 'token';

  UserManager() {
    _storage = GetIt.I<FlutterSecureStorage>();
  }

  Future<String?> getToken() async {
    return _storage.read(key: _key);
  }

  Future<void> setToken(String token) async {
    await _storage.write(key: _key, value: token);
  }

  Future<void> logout() async {
    await _storage.delete(key: _key);
  }
}
