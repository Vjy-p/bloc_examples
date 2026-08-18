import 'package:bloc_examples/products/models/product_model.dart';
import 'package:equatable/equatable.dart';

abstract class WishlistEvent extends Equatable {
  const WishlistEvent();
  @override
  List<Object?> get props => [];
}

class ToggleSaved extends WishlistEvent {
  final ProductModel product;
  const ToggleSaved(this.product);
  @override
  List<Object?> get props => [product.id];
}

class LoadWhishlist extends WishlistEvent {
  const LoadWhishlist();
}

class LoadWhishlistIds extends WishlistEvent {
  const LoadWhishlistIds();
}
