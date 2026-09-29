import 'package:bloc_examples/core/network/dio_client.dart';

class RemoteOrderRepository {
  final client = DioClient.instance.dio;

  Future<List<Map<String, dynamic>>> getOrders() async {
    final data = await client.get('/orders');
    final list = data is List ? data : (data as Map)['orders'] ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> getOrder(String orderId) async {
    final data = await client.get('/orders/$orderId');
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final data = await client.post('/orders', data: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> cancelOrder(String orderId) =>
      client.post('/orders/$orderId/cancel');
}
