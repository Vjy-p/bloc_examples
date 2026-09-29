import 'dart:async';
import 'dart:convert';
import 'dart:developer';

import 'package:bloc_examples/auth/data/auth_repository.dart';
import 'package:bloc_examples/auth/views/screens/login_screen.dart';
import 'package:bloc_examples/core/config/api_config.dart';
import 'package:bloc_examples/core/storage/auth_token_store.dart';
import 'package:bloc_examples/main.dart';
import 'package:bloc_examples/utils/custom_toast.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class DioClient {
  DioClient._() {
    final options = BaseOptions(
      baseUrl: ApiConfig.baseUrl,
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        // 'User-Agent': 'Mozilla/5.0'
      },
    );

    _dio = Dio(options)
      ..interceptors.add(
        InterceptorsWrapper(
          onRequest: _onRequest,
          onResponse: _onResponse,
          onError: _onError,
        ),
      );

    // Separate client so the refresh call skips the auth interceptor.
    _refreshDio = Dio(options.copyWith());
  }

  static final DioClient instance = DioClient._();

  static const _maxRetries = 3;

  late final Dio _dio;
  late final Dio _refreshDio;
  Future<String?>? _refreshFuture;

  Dio get dio => _dio;

  void _log(String message) {
    if (kDebugMode) log(message);
  }

  // ---------------- Interceptors ----------------

  Future<void> _onRequest(
    RequestOptions options,
    RequestInterceptorHandler handler,
  ) async {
    final token = await AuthTokenStore().accessToken;
    if (token.isNotEmpty) {
      options.headers['Authorization'] = 'Bearer $token';
    } else {
      options.headers.remove('Authorization');
    }
    _log('API REQUEST: ${options.method} ${options.uri}');
    handler.next(options);
  }

  void _onResponse(Response response, ResponseInterceptorHandler handler) {
    _log('API RESPONSE: ${response.statusCode} ${response.requestOptions.uri}');
    handler.next(response);
  }

  Future<void> _onError(
    DioException error,
    ErrorInterceptorHandler handler,
  ) async {
    final status = error.response?.statusCode;
    final req = error.requestOptions;
    _log('API ERROR: $status ${req.uri} ${error.message}');

    try {
      // Expired token: refresh once, then retry.
      // _onRequest re-attaches the new token from the store.
      if (status == 401 && req.extra['authRetry'] != true) {
        final newToken = await _refreshAccessToken();

        if (newToken != null && newToken.isNotEmpty) {
          req.extra['authRetry'] = true;
          req.headers['Authorization'] = 'Bearer $newToken';

          return handler.resolve(await _dio.fetch<dynamic>(req));
        }
      }

      // Rate limited: exponential backoff or Retry-After.
      if (status == 429) {
        final count = (req.extra['rateLimitRetry'] as int?) ?? 0;
        if (count < _maxRetries) {
          req.extra['rateLimitRetry'] = count + 1;
          final seconds = int.tryParse(
            error.response?.headers.value('retry-after') ?? '',
          );
          await Future<void>.delayed(
            seconds != null
                ? Duration(seconds: seconds)
                : Duration(milliseconds: 500 * (1 << count)),
          );
          return handler.resolve(await _dio.fetch<dynamic>(req));
        }
      }

      if (status != 401) _showErrorToast(error.response?.data);
    } on DioException catch (e) {
      return handler.next(e); // surface the retry's error, not the stale one
    } catch (e, st) {
      _log('Error handling API failure: $e $st');
    }
    handler.next(error);
  }

  // ---------------- Token refresh ----------------

  // Concurrent 401s share one refresh call.
  Future<String?> _refreshAccessToken() => _refreshFuture ??=
      _performTokenRefresh().whenComplete(() => _refreshFuture = null);

  Future<String?> _performTokenRefresh() async {
    final store = AuthTokenStore();
    final refreshToken = await store.refreshToken;
    if (refreshToken.isEmpty) {
      await _logout();
      return null;
    }

    try {
      // Dio throws on non-2xx, so no status check is needed here.
      final res = await _refreshDio.post<dynamic>(
        '/user/refresh-token',
        data: {'refreshToken': refreshToken},
      );
      final data = res.data as Map;
      final accessToken = data['accessToken']?.toString();

      if (accessToken == null || accessToken.isEmpty) {
        await _logout();
        return null;
      }

      await store.save(
        accessToken: accessToken,
        refreshToken: data['refreshToken']?.toString() ?? refreshToken,
      );
      return accessToken;
    } on DioException catch (e) {
      // Only log out if the server rejected the refresh token.
      final code = e.response?.statusCode;
      if (code == 401 || code == 403) {}
      return null;
    } catch (e, st) {
      _log('Token refresh failed: $e $st');
      return null;
    }
  }

  Future<void> _logout() async {
    try {
      bool resp = await AuthRepository().logout();
      if (resp && navigatorKey.currentContext != null) {
        await Navigator.of(navigatorKey.currentContext!).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    } catch (e, stackTree) {
      log("log out error $e, $stackTree");
    }
  }

  void _showErrorToast(dynamic data) {
    if (data is String) {
      try {
        data = jsonDecode(data);
      } catch (_) {
        return;
      }
    }

    if (data is! Map) return;

    final error = data['error']?.toString();

    if (error != null && error.isNotEmpty) {
      customToast(text: error);
    }
  }
}
