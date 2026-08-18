import 'package:bloc_examples/products/models/product_model.dart';
import 'package:equatable/equatable.dart';

class WishlistState extends Equatable {
  final bool isLoading;
  final bool error;
  final Set<int> savedIds;
  final List<ProductModel> products;

  const WishlistState({
    this.savedIds = const {},
    this.products = const [],
    this.isLoading = false,
    this.error = false,
  });

  WishlistState copyWith({
    Set<int>? savedIds,
    List<ProductModel>? products,
    bool? isLoading,
    bool? error,
  }) => WishlistState(
    savedIds: savedIds ?? this.savedIds,
    products: products ?? this.products,
    isLoading: isLoading ?? this.isLoading,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [savedIds, products, isLoading, error];
}
