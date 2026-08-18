import 'dart:convert';
import 'dart:developer';

import 'package:bloc_examples/products/models/category_model.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:http/http.dart' as http;

class ProductServices {
  Future<List<CategoryModel>?> fetchCategories() async {
    final url = 'https://dummyjson.com/products/categories';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
    );

    log("API ${response.request}\n${response.statusCode}\n${response.body}");

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => CategoryModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch categories');
    }
  }

  Future<List<ProductModel>> fetchProductsbyCategory({
    required String category,
    required int start,
    required int limit,
  }) async {
    final url =
        'https://dummyjson.com/products/category/$category?skip=$start&limit=$limit';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
    );

    log("API ${response.request}\n${response.statusCode}\n${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      final List products = data['products'] ?? [];

      return products.map((e) => ProductModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch products');
    }
  }

  Future<List<ProductModel>> fetchProducts(int start, int limit) async {
    final url = 'https://dummyjson.com/products?skip=$start&limit=$limit';

    final response = await http.get(
      Uri.parse(url),
      headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
    );

    log("API ${response.request}\n${response.statusCode}\n${response.body}");

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);

      final List products = data['products'] ?? [];

      return products.map((e) => ProductModel.fromJson(e)).toList();
    } else {
      throw Exception('Failed to fetch products');
    }
  }

  Future<List<ProductModel>> searchProducts({
    required String search,
    required int index,
    required int limit,
  }) async {
    try {
      final url =
          'https://dummyjson.com/products/search?q=$search&skip=$index&limit=$limit';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Accept': 'application/json', 'User-Agent': 'Mozilla/5.0'},
      );

      log("API ${response.request}\n${response.statusCode}\n${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = jsonDecode(response.body);

        final List products = data['products'] ?? [];

        return products.map((e) => ProductModel.fromJson(e)).toList();
      } else {
        log("Error search $response");
        throw Exception('Failed to fetch products');
      }
    } catch (e, stackTree) {
      log("Error search $e $stackTree");
      return [];
    }
  }
}
