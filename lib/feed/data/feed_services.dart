import 'dart:developer';

import 'package:bloc_examples/core/network/dio_client.dart';
import 'package:bloc_examples/feed/models/feed_model.dart';
import 'package:dio/dio.dart';

class FeedServices {
  FeedServices({Dio? api}) : _api = api ?? DioClient.instance.dio;
  final Dio _api;

  Future<List<FeedModel>?> fetchPosts({
    required int page,
    required int limit,
  }) async {
    await Future.delayed(const Duration(seconds: 2));

    return List.generate(limit, (index) {
      return FeedModel(
        id: 'id_${page}_$index',
        imageUrl: 'https://picsum.photos/200/300?random=$page$index',
        caption: 'Post $index from page $page',
        isLiked: false,
      );
    });
  }

  Future<List<FeedModel>?> fetchPost({
    required int page,
    required int limit,
  }) async {
    try {
      final url = '/posts?&skip=$page&limit=$limit';

      final response = await _api.get(url);

      log('resp ${response.statusCode} ${response.data} ');

      if (response.data != null) {
        final resp = response.data;

        final respList = resp['posts'] as List;

        return respList.map((e) => FeedModel.fromJson(e)).toList();
      } else {
        throw Exception(response.statusMessage ?? 'Something went wrong');
      }
    } catch (e, stackTree) {
      log('Error get posts $e, $stackTree');
      rethrow;
    }
  }
}
