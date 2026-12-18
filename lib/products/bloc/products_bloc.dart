import 'dart:developer';

import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/data/product_services.dart';
import 'package:bloc_examples/products/models/category_model.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/utils/custom_loading.dart';
import 'package:bloc_examples/utils/debounce.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

class ProductsBloc extends Bloc<ProductEvent, ProductState> {
  ProductsBloc({ProductServices? api})
    : api = api ?? ProductServices(),
      super(ProductState()) {
    on<FetchProduct>(_onFetchProduct);
    on<FetchCategories>(_onFetchCategories);
    on<FetchProductsByCategory>(_onFetchProductsByCategory);
    on<SearchProducts>(
      _onSearchProducts,
      transformer: debounce(const Duration(milliseconds: 400)),
    );
  }
  final ProductServices api;
  static const int _limit = 10;

  Future<void> _onFetchProduct(
    FetchProduct event,
    Emitter<ProductState> emit,
  ) async {
    if (state.hasReachedMax) return;

    try {
      List<ProductModel> products = [];

      if (state.status == ProductStatus.initial) {
        final resp = await api.fetchProducts(0, _limit);
        if (resp != null) {
          final List data = resp['products'] ?? [];
          products = data.map((e) => ProductModel.fromJson(e)).toList();
        }

        return emit(
          state.copyWith(
            status: ProductStatus.success,
            products: products,
            hasReachedMax: products.length < _limit,
          ),
        );
      } else {
        final start = state.products.length;

        final resp = await api.fetchProducts(start, _limit);
        if (resp != null) {
          final List data = resp['products'] ?? [];
          products = data.map((e) => ProductModel.fromJson(e)).toList();
        }

        emit(
          products.isEmpty
              ? state.copyWith(hasReachedMax: true)
              : state.copyWith(
                  status: ProductStatus.success,
                  products: List.of(state.products)..addAll(products),
                  hasReachedMax: products.length < _limit,
                ),
        );
      }
    } catch (e) {
      log('product error $e');
      emit(state.copyWith(status: ProductStatus.failure));
    } finally {
      stopLoading();
    }
  }

  Future<void> _onFetchCategories(
    FetchCategories event,
    Emitter<ProductState> emit,
  ) async {
    try {
      emit(state.copyWith(status: ProductStatus.categoryLoading));
      List<CategoryModel> categories = [];
      final resp = await api.fetchCategories();
      if (resp.isNotEmpty) {
        final List data = resp;
        categories = data.map((e) => CategoryModel.fromJson(e)).toList();
      }

      emit(state.copyWith(status: ProductStatus.categoryLoaded));
      return emit(state.copyWith(categories: categories));
    } catch (e) {
      log('getting categories error $e');
      emit(state.copyWith(status: ProductStatus.failure));
    }
  }

  Future<void> _onFetchProductsByCategory(
    FetchProductsByCategory event,
    Emitter<ProductState> emit,
  ) async {
    if (state.selectedCategory?.name != event.category.name) {
      emit(
        state.copyWith(
          status: ProductStatus.categoryLoading,
          selectedCategory: event.category,
          isLastCategoryProduct: false,
          categoryProducts: [],
        ),
      );
    }
    if (state.isLastCategoryProduct) {
      emit(state.copyWith(status: ProductStatus.categoryLoaded));
      return;
    }

    try {
      List<ProductModel> products = [];

      if (state.categoryProducts.isEmpty) {
        final resp = await api.fetchProductsbyCategory(
          category: event.category.name ?? '',
          start: 0,
          limit: _limit,
        );
        if (resp != null) {
          final List data = resp['products'] ?? [];
          products = data.map((e) => ProductModel.fromJson(e)).toList();
        }

        return emit(
          state.copyWith(
            status: ProductStatus.categoryLoaded,
            categoryProducts: products,
            isLastCategoryProduct: products.length < _limit,
          ),
        );
      } else {
        final start = state.categoryProducts.length;

        final resp = await api.fetchProductsbyCategory(
          category: event.category.name ?? '',
          start: start,
          limit: _limit,
        );

        if (resp != null) {
          final List data = resp['products'] ?? [];
          products = data.map((e) => ProductModel.fromJson(e)).toList();
        }

        return emit(
          products.isEmpty
              ? state.copyWith(
                  isLastCategoryProduct: true,
                  status: ProductStatus.categoryLoaded,
                )
              : state.copyWith(
                  status: ProductStatus.categoryLoaded,
                  categoryProducts: List.of(state.categoryProducts)
                    ..addAll(products),
                  isLastCategoryProduct: products.length < _limit,
                ),
        );
      }
    } catch (e) {
      log('getting products by category error $e');
      emit(state.copyWith(status: ProductStatus.failure));
    } finally {
      stopLoading();
    }
  }

  Future<void> _onSearchProducts(
    SearchProducts event,
    Emitter<ProductState> emit,
  ) async {
    final query = event.query.trim();
    if (query.isEmpty) {
      emit(
        state.copyWith(
          searchQuery: '',
          searchResults: const [],
          status: ProductStatus.searchLoaded,
          isLastSearchProduct: true,
        ),
      );
      return;
    }

    try {
      emit(
        state.copyWith(
          status: ProductStatus.searchLoading,
          searchQuery: query,
          isLastSearchProduct: false,
        ),
      );

      List<ProductModel> products = [];
      final index = state.searchResults.length;

      final resp = await api.searchProducts(
        search: query,
        index: index,
        limit: _limit,
      );

      if (resp != null) {
        final List data = resp['products'] ?? [];
        products = data.map((e) => ProductModel.fromJson(e)).toList();
      }

      // log("get resp $products");

      return emit(
        products.isEmpty
            ? state.copyWith(
                searchQuery: query,
                isLastSearchProduct: true,
                status: ProductStatus.searchLoaded,
                searchResults: [],
              )
            : state.copyWith(
                searchQuery: query,
                status: ProductStatus.searchLoaded,
                searchResults: state.searchQuery == query
                    ? [...state.searchResults, ...products]
                    : products,
                isLastSearchProduct: products.length < _limit,
              ),
      );
    } catch (e) {
      log('search products error $e');
      emit(state.copyWith(status: ProductStatus.failure));
    } finally {
      stopLoading();
    }
  }
}
