import 'package:bloc_examples/products/models/product_model.dart';
import 'package:equatable/equatable.dart';

class OrderState extends Equatable {
  final List<OrderSummary> orders;
  const OrderState({this.orders = const []});
  OrderState copyWith({Set<int>? savedIds, List<OrderSummary>? orders}) =>
      OrderState(orders: orders ?? this.orders);
  @override
  List<Object?> get props => [orders];
}

class OrderSummary extends Equatable {
  final String id;
  final List<ProductModel> products;
  final String status;
  final DateTime createdAt;
  final double total;
  const OrderSummary({
    required this.id,
    required this.products,
    required this.status,
    required this.createdAt,
    required this.total,
  });
  @override
  List<Object?> get props => [id, status, total, createdAt];
}
