import 'package:bloc_examples/products/models/category_model.dart';

abstract class ProductEvent {}

class FetchProduct extends ProductEvent {}

class SearchProducts extends ProductEvent {
  final String query;
  SearchProducts(this.query);
}

class FetchCategories extends ProductEvent {}

class FetchProductsByCategory extends ProductEvent {
  CategoryModel category;
  FetchProductsByCategory(this.category);
}
