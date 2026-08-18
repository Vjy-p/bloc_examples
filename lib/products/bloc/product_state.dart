import 'package:bloc_examples/products/models/category_model.dart';
import 'package:bloc_examples/products/models/product_model.dart';

enum ProductStatus {
  initial,
  categoryLoading,
  categoryLoaded,
  success,
  failure,
  searchLoading,
  searchLoaded,
}

class ProductState {
  final ProductStatus status;
  final List<ProductModel> products;
  final bool hasReachedMax;
  final List<CategoryModel> categories;
  final CategoryModel? selectedCategory;
  final List<ProductModel> categoryProducts;
  final bool isLastCategoryProduct;
  final List<ProductModel> searchResults;
  final String searchQuery;
  final bool isLastSearchProduct;

  ProductState({
    this.status = ProductStatus.initial,
    this.products = const [],
    this.hasReachedMax = false,
    this.categories = const [],
    this.selectedCategory,
    this.categoryProducts = const [],
    this.isLastCategoryProduct = false,
    this.searchResults = const [],
    this.searchQuery = '',
    this.isLastSearchProduct = false,
  });

  ProductState copyWith({
    ProductStatus? status,
    List<ProductModel>? products,
    bool? hasReachedMax,
    bool? isLastCategoryProduct,
    List<CategoryModel>? categories,
    CategoryModel? selectedCategory,
    List<ProductModel>? categoryProducts,
    List<ProductModel>? searchResults,
    String? searchQuery,
    bool? isLastSearchProduct,
  }) {
    return ProductState(
      status: status ?? this.status,
      products: products ?? this.products,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      categories: categories ?? this.categories,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      categoryProducts: categoryProducts ?? this.categoryProducts,
      isLastCategoryProduct:
          isLastCategoryProduct ?? this.isLastCategoryProduct,
      searchResults: searchResults ?? this.searchResults,
      searchQuery: searchQuery ?? this.searchQuery,
      isLastSearchProduct: isLastSearchProduct ?? this.isLastSearchProduct,
    );
  }
}
