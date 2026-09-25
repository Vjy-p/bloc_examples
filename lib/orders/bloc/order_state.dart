import 'package:bloc_examples/orders/models/order_model.dart';
import 'package:equatable/equatable.dart';

class OrderState extends Equatable {
  final List<OrderModel> orders;
  const OrderState({this.orders = const []});
  OrderState copyWith({Set<int>? savedIds, List<OrderModel>? orders}) =>
      OrderState(orders: orders ?? this.orders);
  @override
  List<Object?> get props => [orders];
}

// class OrderSummary extends Equatable {
//   final String id;
//   final List<ProductModel> products;
//   final OrderStatus status;
//   final DateTime createdAt;
//   final DateTime? confirmedAt;
//   final DateTime? dispatchedAt;
//   final DateTime? outForDeliveredAt;
//   final DateTime? deliveredAt;
//   final double total;
//   const OrderSummary({
//     required this.id,
//     required this.products,
//     required this.status,
//     required this.createdAt,
//     required this.total,
//     this.confirmedAt,
//     this.dispatchedAt,
//     this.outForDeliveredAt,
//     this.deliveredAt,
//   });
//   @override
//   List<Object?> get props => [id, status, total, createdAt];
// }
