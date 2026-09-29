import 'dart:developer';

import 'package:bloc_examples/core/network/dio_client.dart';
import 'package:dio/dio.dart';

class ChatServices {
  ChatServices({Dio? api}) : _api = api ?? DioClient.instance.dio;
  final Dio _api;
  final int userId = 123456;

  Future<Map<String, dynamic>?> getChatHistory() async {
    const url = "/chat";

    final response = await _api.get(url);
    log("chat $response");

    return response.data;
  }
}
