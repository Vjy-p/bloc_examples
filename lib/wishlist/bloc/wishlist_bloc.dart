import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:bloc_examples/wishlist/data/wishlist_repository.dart';

class WishlistBloc extends Bloc<WishlistEvent, WishlistState> {
  final WishlistRepository wishlistRepository = WishlistRepository();

  WishlistBloc() : super(const WishlistState()) {
    on<LoadWhishlist>(loadWhishList);
    on<LoadWhishlistIds>(loadWhishListIds);
    on<ToggleSaved>(toggleSaved);
    loadWhishListIds;
  }

  Future loadWhishList(LoadWhishlist event, Emitter<WishlistState> emit) async {
    final products = await wishlistRepository.getAll();
    emit(state.copyWith(products: products));
    log('load products $products');
    loadWhishListIds;
  }

  Future loadWhishListIds(
    LoadWhishlistIds event,
    Emitter<WishlistState> emit,
  ) async {
    final productIds = await wishlistRepository.getAllSavedIds();
    emit(
      state.copyWith(savedIds: productIds.map((id) => int.parse(id)).toSet()),
    );
    log('load products ids $productIds');
  }

  Future toggleSaved(ToggleSaved event, Emitter<WishlistState> emit) async {
    final ids = {...state.savedIds};
    final id = event.product.id ?? -1;
    final List<ProductModel> products = List.from(
      await wishlistRepository.getAll(),
    );

    if (ids.contains(id)) {
      ids.remove(id);
      products.removeWhere((e) => e.id == id);
      wishlistRepository.removeProduct(id);
    } else {
      ids.add(id);
      products.add(event.product);
      wishlistRepository.saveProduct(event.product);
    }

    emit(state.copyWith(savedIds: ids, products: products));
  }
}
