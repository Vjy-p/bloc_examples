import 'package:bloc_examples/products/data/product_services.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  late Dio dio;
  late DioAdapter dioAdapter;
  late ProductServices service;

  setUp(() {
    dio = Dio(
      BaseOptions(
        baseUrl: 'https://dummyjson.com',
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
          // 'User-Agent': 'Mozilla/5.0'
        },
      ),
    );

    dioAdapter = DioAdapter(dio: dio);

    dio.httpClientAdapter = dioAdapter;

    service = ProductServices(api: dio);
  });

  tearDown(() {
    dio.close();
  });

  test('fetchProducts returns products successfully', () async {
    dioAdapter.onGet(
      '/products?skip=0&limit=10',
      (server) => server.reply(200, {
        'products': [
          {'id': 1, 'title': 'Test Product', 'price': 99.99},
        ],
        'total': 1,
        'skip': 0,
        'limit': 10,
      }),
    );

    final result = await service.fetchProducts(0, 10);

    expect(result, isNotNull);
    expect(result!['products'], hasLength(1));
    expect(result['products'][0]['title'], 'Test Product');
    expect(result['total'], 1);
  });

  test('fetchProducts sends the correct pagination parameters', () async {
    dioAdapter.onGet(
      '/products?skip=10&limit=10',
      (server) => server.reply(200, {
        'products': [
          {'id': 11, 'title': 'Product 11'},
        ],
        'total': 11,
        'skip': 10,
        'limit': 10,
      }),
    );

    final result = await service.fetchProducts(10, 10);

    expect(result, isNotNull);
    expect(result!['skip'], 10);
    expect(result['products'][0]['id'], 11);
  });

  test('fetchCategories returns categories successfully', () async {
    dioAdapter.onGet(
      '/products/categories',
      (server) => server.reply(200, [
        {
          'slug': 'beauty',
          'name': 'Beauty',
          'url': 'https://dummyjson.com/products/category/beauty',
        },
        {
          'slug': 'furniture',
          'name': 'Furniture',
          'url': 'https://dummyjson.com/products/category/furniture',
        },
      ]),
    );

    final result = await service.fetchCategories();

    expect(result, hasLength(2));
    expect(result[0]['slug'], 'beauty');
    expect(result[1]['name'], 'Furniture');
  });

  test('searchProducts returns matching products', () async {
    dioAdapter.onGet(
      '/products/search?q=phone&skip=0&limit=10',
      (server) => server.reply(200, {
        'products': [
          {'id': 1, 'title': 'Phone'},
        ],
        'total': 1,
        'skip': 0,
        'limit': 10,
      }),
    );

    final result = await service.searchProducts(
      search: 'phone',
      index: 0,
      limit: 10,
    );

    expect(result, isNotNull);
    expect(result!['products'], hasLength(1));
    expect(result['products'][0]['title'], 'Phone');
  });

  test('fetchProducts throws DioException for HTTP 500', () async {
    dioAdapter.onGet(
      '/products?skip=0&limit=10',
      (server) => server.reply(500, {'message': 'Internal server error'}),
    );

    expect(() => service.fetchProducts(0, 10), throwsA(isA<DioException>()));
  });
}
