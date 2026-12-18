import 'package:bloc_examples/products/models/category_model.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CategoryModel', () {
    test('parses JSON correctly', () {
      final json = {
        'slug': 'beauty',
        'name': 'Beauty',
        'url': 'https://dummyjson.com/products/category/beauty',
      };

      final category = CategoryModel.fromJson(json);

      expect(category.slug, 'beauty');
      expect(category.name, 'Beauty');
      expect(category.url, 'https://dummyjson.com/products/category/beauty');
    });

    test('converts model to JSON correctly', () {
      final category = CategoryModel(
        slug: 'beauty',
        name: 'Beauty',
        url: 'https://dummyjson.com/products/category/beauty',
      );

      expect(category.toJson(), {
        'slug': 'beauty',
        'name': 'Beauty',
        'url': 'https://dummyjson.com/products/category/beauty',
      });
    });

    test('supports nullable fields', () {
      final category = CategoryModel.fromJson({});

      expect(category.slug, isNull);
      expect(category.name, isNull);
      expect(category.url, isNull);
    });
  });
}
