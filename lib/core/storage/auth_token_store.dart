import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class AuthTokenStore {
  static const storage = FlutterSecureStorage();

  static const _accessTokenKey = 'auth_access_token';
  static const _refreshTokenKey = 'auth_refresh_token';

  Future<String> get accessToken async {
    return await storage.read(key: _accessTokenKey) ?? '';
  }

  Future<String> get refreshToken async {
    return await storage.read(key: _refreshTokenKey) ?? '';
  }

  Future<void> save({required String accessToken, String? refreshToken}) async {
    await storage.write(key: _accessTokenKey, value: accessToken);
    if (refreshToken != null) {
      await storage.write(key: _refreshTokenKey, value: refreshToken);
    }
  }

  Future<void> clear() async {
    await storage.delete(key: _accessTokenKey);
    await storage.delete(key: _refreshTokenKey);
  }
}
