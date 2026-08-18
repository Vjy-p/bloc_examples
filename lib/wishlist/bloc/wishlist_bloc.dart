import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:bloc_examples/wishlist/data/wishlist_repository.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final WishlistRepository wishlistRepository = WishlistRepository();

  WishlistBloc() : super(const WishlistState()) {
    on<LoadWhishlist>((event, emit) async {
      final products = await wishlistRepository.getAll();
      emit(state.copyWith(products: products));
      log("load products $products");
    });
    on<LoadWhishlistIds>((event, emit) async {
      final productIds = await wishlistRepository.getAllSavedIds();
      emit(
        state.copyWith(savedIds: productIds.map((id) => int.parse(id)).toSet()),
      );
      log("load products ids $productIds");
    });
    on<ToggleSaved>((event, emit) async {
      final ids = {...state.savedIds};
      final id = event.product.id ?? -1;
      final List<ProductModel> products = List.from(
        await wishlistRepository.getAll(),
      );

      if (ids.contains(id)) {
        ids.remove(id);
        products.removeWhere((e) => e.id == id);
      } else {
        ids.add(id);
        products.add(event.product);
      }

      wishlistRepository.save(products);
      wishlistRepository.saveIds(ids.map((id) => id.toString()).toList());
      emit(state.copyWith(savedIds: ids, products: products));
    });
  }
}
