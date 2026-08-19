import 'dart:convert';
import 'dart:developer';

import 'package:bloc_examples/orders/bloc/order_state.dart';
import 'package:bloc_examples/orders/models/order_status.dart';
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
    'products': order.products.map((e) => e.toJson()).toList(),
    'status': order.status.name,
    'createdAt': order.createdAt.toIso8601String(),
    'confirmedAt': order.confirmedAt?.toIso8601String(),
    'dispatchedAt': order.dispatchedAt?.toIso8601String(),
    'outForDeliveredAt': order.outForDeliveredAt?.toIso8601String(),
    'deliveredAt': order.deliveredAt?.toIso8601String(),
    'total': order.total,
  };

  OrderSummary _fromJson(Map<String, dynamic> json) => OrderSummary(
    id: json['id'].toString(),
    status: OrderStatus.values.firstWhere(
      (e) => e.name == json['status'],
      orElse: () => OrderStatus.ordered,
    ),
    createdAt: DateTime.parse(json['createdAt'].toString()),
    confirmedAt: json['confirmedAt'] != null
        ? DateTime.parse(json['confirmedAt'] as String)
        : null,
    dispatchedAt: json['dispatchedAt'] != null
        ? DateTime.parse(json['dispatchedAt'] as String)
        : null,
    outForDeliveredAt: json['outForDeliveredAt'] != null
        ? DateTime.parse(json['outForDeliveredAt'] as String)
        : null,
    deliveredAt: json['deliveredAt'] != null
        ? DateTime.parse(json['deliveredAt'] as String)
        : null,
    total: (json['total'] as num).toDouble(),
    products: (json['products'] as List? ?? const [])
        .map((e) => ProductModel.fromJson(Map<String, dynamic>.from(e as Map)))
        .toList(),
  );
}
