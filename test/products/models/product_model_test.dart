import 'package:bloc_examples/products/models/product_model.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/create_test_product.dart';

void main() {
  group('ProductModel', () {
    test('serializes and deserializes a product', () {
      final original = createTestProduct(
        id: 10,
        title: 'Phone',
        price: 499.99,
        quantity: 2,
      );

      final json = original.toJson();
      final restored = ProductModel.fromJson(json);

      expect(restored.id, 10);
      expect(restored.title, 'Phone');
      expect(restored.price, 499.99);
      expect(restored.quantity, 2);
      expect(restored.tags, ['test', 'product']);
      expect(restored.images, ['https://example.com/product-10.jpg']);
      expect(restored.meta?.barcode, '123456789');
    });

    test('uses defaults for missing list fields and quantity', () {
      final product = ProductModel.fromJson({
        'id': 1,
        'title': 'Minimal Product',
      });

      expect(product.tags, isEmpty);
      expect(product.reviews, isEmpty);
      expect(product.images, isEmpty);
      expect(product.quantity, 0);
    });
  });
}
