import 'dart:convert';
import 'dart:developer';

import 'package:bloc_examples/orders/bloc/order_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../products/models/product_model.dart';

class OrderRepository {
  static const _key = 'neon_orders_v1';

  Future<List<OrderSummary>> getOrders() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    return raw
        .map((e) => _fromJson(jsonDecode(e) as Map<String, dynamic>))
        .toList();
  }

  Future<bool> saveOrders(List<OrderSummary> orders) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      bool resp = await prefs.setStringList(
        _key,
        orders.map((e) => jsonEncode(_toJson(e))).toList(),
      );
      log("saved orders $resp");
      return resp;
    } catch (e, stackTree) {
      log("error save orders $e $stackTree");
      return false;
    }
  }

  Map<String, dynamic> _toJson(OrderSummary order) => {
    'id': order.id,
    'status': order.status,
    'createdAt': order.createdAt.toIso8601String(),
    'total': order.total,
    'products': order.products.map((p) => p.toJson()).toList(),
  };

  OrderSummary _fromJson(Map<String, dynamic> json) => OrderSummary(
    id: json['id'].toString(),
    status: json['status'].toString(),
    createdAt: DateTime.parse(json['createdAt'].toString()),
    total: (json['total'] as num).toDouble(),
    products: (json['products'] as List? ?? const [])
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}
