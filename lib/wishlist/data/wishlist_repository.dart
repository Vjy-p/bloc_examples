import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../products/models/product_model.dart';

class WishlistRepository {
  static const _key = 'neon_wishlist_v1';
  static const _keyIds = 'neon_wishlist_v1_ids';

  Future<List<ProductModel>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_key) ?? const [];
    return raw
        .map(
          (e) => ProductModel.fromJson(jsonDecode(e) as Map<String, dynamic>),
        )
        .toList();
  }

  Future<void> save(List<ProductModel> products) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _key,
      products.map((e) => jsonEncode(e.toJson())).toList(),
    );
  }

  Future<List<String>> getAllSavedIds() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getStringList(_keyIds) ?? const [];
    return raw;
  }

  Future<void> saveIds(List<String> productIds) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_keyIds, productIds);
  }
}
