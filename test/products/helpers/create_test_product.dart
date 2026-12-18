import 'package:bloc_examples/products/models/product_model.dart';

ProductModel createTestProduct({
  int id = 1,
  String title = 'Test Product',
  String category = 'beauty',
  double price = 10.0,
  int quantity = 0,
}) {
  return ProductModel(
    id: id,
    title: title,
    description: 'Test product description',
    category: category,
    price: price,
    discountPercentage: 0.0,
    rating: 4.5,
    stock: 20,
    tags: ['test', 'product'],
    brand: 'Test Brand',
    sku: 'TEST-$id',
    weight: 1,
    dimensions: Dimensions(width: 10, height: 10, depth: 5),
    warrantyInformation: '1 year warranty',
    shippingInformation: 'Ships in 2 days',
    availabilityStatus: 'In Stock',
    reviews: [],
    returnPolicy: '30 days return',
    minimumOrderQuantity: 1,
    meta: Meta(
      createdAt: DateTime.utc(2026, 1, 1),
      updatedAt: DateTime.utc(2026, 1, 2),
      barcode: '123456789',
      qrCode: 'test-qr',
    ),
    images: ['https://example.com/product-$id.jpg'],
    thumbnail: 'https://example.com/thumbnail-$id.jpg',
    quantity: quantity,
  );
}
