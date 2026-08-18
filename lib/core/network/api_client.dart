import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/api_config.dart';
import '../storage/auth_token_store.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client _client;
  final AuthTokenStore _tokenStore;
  final String baseUrl;

  ApiClient({
    http.Client? client,
    AuthTokenStore? tokenStore,
    this.baseUrl = ApiConfig.baseUrl,
  }) : _client = client ?? http.Client(),
       _tokenStore = tokenStore ?? AuthTokenStore();

  Future<Map<String, String>> _headers({bool authenticated = false}) async {
    final headers = <String, String>{
      'Accept': 'application/json',
      'Content-Type': 'application/json; charset=UTF-8',
    };
    if (authenticated) {
      final token = await _tokenStore.accessToken;
      if (token != null && token.isNotEmpty) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Uri _uri(String path, [Map<String, dynamic>? query]) {
    final base = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    final cleanPath = path.startsWith('/') ? path : '/$path';
    return Uri.parse('$base$cleanPath').replace(
      queryParameters: query?.map((key, value) => MapEntry(key, '$value')),
    );
  }

  Future<dynamic> get(
    String path, {
    Map<String, dynamic>? query,
    bool authenticated = false,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    return _send(() => _client.get(_uri(path, query), headers: headers));
  }

  Future<dynamic> post(
    String path, {
    Object? body,
    bool authenticated = false,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    return _send(() => _client.post(
          _uri(path),
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> put(
    String path, {
    Object? body,
    bool authenticated = false,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    return _send(() => _client.put(
          _uri(path),
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> patch(
    String path, {
    Object? body,
    bool authenticated = false,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    return _send(() => _client.patch(
          _uri(path),
          headers: headers,
          body: body == null ? null : jsonEncode(body),
        ));
  }

  Future<dynamic> delete(
    String path, {
    bool authenticated = false,
  }) async {
    final headers = await _headers(authenticated: authenticated);
    return _send(() => _client.delete(_uri(path), headers: headers));
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request().timeout(ApiConfig.receiveTimeout);
      final decoded = response.body.isEmpty ? null : jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        final message = decoded is Map && decoded['message'] != null
            ? decoded['message'].toString()
            : 'Request failed with status ${response.statusCode}';
        throw ApiException(message, statusCode: response.statusCode);
      }
      return decoded;
    } on ApiException {
      rethrow;
    } on TimeoutException catch (e) {
      throw ApiException('Request timed out', cause: e);
    } on FormatException catch (e) {
      throw ApiException('Invalid server response', cause: e);
    } catch (e) {
      throw ApiException('Network request failed', cause: e);
    }
  }

  void close() => _client.close();
}
