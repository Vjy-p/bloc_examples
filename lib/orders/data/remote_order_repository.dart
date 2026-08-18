import '../../core/network/api_client.dart';

class RemoteOrderRepository {
  final ApiClient api;
  RemoteOrderRepository(this.api);

  Future<List<Map<String, dynamic>>> getOrders() async {
    final data = await api.get('/orders', authenticated: true);
    final list = data is List ? data : (data as Map)['orders'] ?? [];
    return list.map((e) => Map<String, dynamic>.from(e as Map)).toList();
  }

  Future<Map<String, dynamic>> getOrder(String orderId) async {
    final data = await api.get('/orders/$orderId', authenticated: true);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<Map<String, dynamic>> createOrder(Map<String, dynamic> payload) async {
    final data = await api.post('/orders', authenticated: true, body: payload);
    return Map<String, dynamic>.from(data as Map);
  }

  Future<void> cancelOrder(String orderId) =>
      api.post('/orders/$orderId/cancel', authenticated: true);
}
