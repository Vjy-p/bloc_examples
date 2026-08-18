import '../../core/network/api_client.dart';
import '../../core/storage/auth_token_store.dart';

class AuthSession {
  final String accessToken;
  final String? refreshToken;
  final Map<String, dynamic>? user;

  const AuthSession({required this.accessToken, this.refreshToken, this.user});
}

abstract class AuthRepository {
  Future<AuthSession> signIn({required String email, required String password});
  Future<AuthSession> signUp({
    required String name,
    required String email,
    required String password,
  });
  Future<void> logout();
  Future<String?> currentToken();
}

class RemoteAuthRepository implements AuthRepository {
  final ApiClient api;
  final AuthTokenStore tokens;

  RemoteAuthRepository({required this.api, AuthTokenStore? tokens})
    : tokens = tokens ?? AuthTokenStore();

  @override
  Future<AuthSession> signIn({
    required String email,
    required String password,
  }) async {
    final data = await api.post(
      '/auth/login',
      body: {'email': email, 'password': password},
    );
    final map = Map<String, dynamic>.from(data as Map);
    final token = (map['accessToken'] ?? map['token'] ?? '').toString();
    if (token.isEmpty) {
      throw StateError(
        'Authentication response did not contain an access token.',
      );
    }
    await tokens.save(
      accessToken: token,
      refreshToken: map['refreshToken']?.toString(),
    );
    return AuthSession(
      accessToken: token,
      refreshToken: map['refreshToken']?.toString(),
      user: map['user'] as Map<String, dynamic>?,
    );
  }

  @override
  Future<AuthSession> signUp({
    required String name,
    required String email,
    required String password,
  }) async {
    final data = await api.post(
      '/auth/register',
      body: {'name': name, 'email': email, 'password': password},
    );
    final map = Map<String, dynamic>.from(data as Map);
    final token = (map['accessToken'] ?? map['token'] ?? '').toString();
    if (token.isEmpty) {
      throw StateError(
        'Registration response did not contain an access token.',
      );
    }
    await tokens.save(
      accessToken: token,
      refreshToken: map['refreshToken']?.toString(),
    );
    return AuthSession(
      accessToken: token,
      refreshToken: map['refreshToken']?.toString(),
      user: map['user'] as Map<String, dynamic>?,
    );
  }

  @override
  Future<void> logout() => tokens.clear();

  @override
  Future<String?> currentToken() => tokens.accessToken;
}
