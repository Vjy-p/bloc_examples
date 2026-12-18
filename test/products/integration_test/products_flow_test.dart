import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/products/data/product_services.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_mock_adapter/http_mock_adapter.dart';

void main() {
  late Dio dio;
  late DioAdapter adapter;
  late ProductServices service;
  late ProductsBloc bloc;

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

    adapter = DioAdapter(dio: dio);
    dio.httpClientAdapter = adapter;

    service = ProductServices(api: dio);
    bloc = ProductsBloc(api: service);
  });

  tearDown(() async {
    await bloc.close();
    dio.close();
  });

  test('loads products through ProductsBloc and ProductServices', () async {
    adapter.onGet(
      '/products?skip=0&limit=10',
      (server) => server.reply(200, {
        'products': [
          {
            'id': 1,
            'title': 'Test Product',
            'description': 'Integration test product',
            'price': 99.99,
            'rating': 4.5,
            'brand': 'Test Brand',
            'thumbnail': '',
            'images': [],
            'reviews': [],
            'tags': [],
          },
        ],
        'total': 1,
        'skip': 0,
        'limit': 10,
      }),
    );

    final future = bloc.stream.firstWhere(
      (state) => state.status == ProductStatus.success,
    );

    bloc.add(FetchProduct());

    final state = await future;

    expect(state.products, hasLength(1));
    expect(state.products.first.title, 'Test Product');
    expect(state.products.first.id, 1);
  });
}
