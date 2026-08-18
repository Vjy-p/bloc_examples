import 'package:bloc_examples/products/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class OrderEvent extends Equatable {
  const OrderEvent();
  @override
  List<Object?> get props => [];
}

class PlaceOrder extends OrderEvent {
  final List<ProductModel> products;
  const PlaceOrder(this.products);
  @override
  List<Object?> get props => [products];
}

class LoadOrders extends OrderEvent {
  const LoadOrders();
}

class CancelOrder extends OrderEvent {
  final String id;
  const CancelOrder(this.id);
  @override
  List<Object?> get props => [id];
}
