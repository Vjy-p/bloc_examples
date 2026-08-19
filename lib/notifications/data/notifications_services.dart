import 'dart:convert';
import 'dart:developer';

import 'package:bloc_examples/notifications/models/notification_model.dart';
import 'package:http/http.dart' as http;

class NotificationsServices {
  Future<List<NotificationModel>> loadNotifications({
    required int index,
    required int limit,
  }) async {
    try {
      final url =
          'https://dummyjson.com/notifications?&skip=$index&limit=$limit';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
      );

      log("API ${response.request}\n${response.statusCode}\n${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final List notifications = data['notifications'] ?? [];

        return notifications.map((e) => NotificationModel.fromJson(e)).toList();
      } else {
        log("Error search $response");
        throw Exception('Failed to fetch notifications');
      }
    } catch (e, stackTree) {
      log("Error search $e $stackTree");
      // return [];
      throw Exception('Failed to fetch notifications');
    }
  }

  Future<bool> deleteNotificationByID(String id) async {
    final url = 'https://dummyjson.com/notifications/$id';
    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
    );

    log("API ${response.request}\n${response.statusCode}\n${response.body}");

    if (response.statusCode == 200) {
      // final Map<String, dynamic> data = jsonDecode(response.body);

      return true;
    } else {
      // throw Exception('Failed to delete notification');
      // return false;
      throw Exception('Failed to delete notification');
    }
  }

  Future<bool> deleteAllNotifications() async {
    final url = 'https://dummyjson.com/notifications';
    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
    );

    log("API ${response.request}\n${response.statusCode}\n${response.body}");

    if (response.statusCode == 200) {
      // final Map<String, dynamic> data = jsonDecode(response.body);

      return true;
    } else {
      throw Exception('Failed to delete all notifications');
    }
  }

  Future<bool> deleteNotifications({required List<String> ids}) async {
    final url = 'https://dummyjson.com/notifications/$ids';
    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
    );

    log("API ${response.request}\n${response.statusCode}\n${response.body}");

    if (response.statusCode == 200) {
      // final Map<String, dynamic> data = jsonDecode(response.body);

      return true;
    } else {
      throw Exception('Failed to delete notifications');
    }
  }
}
