import 'package:bloc_examples/products/bloc/product_event.dart';
import 'package:bloc_examples/products/bloc/product_state.dart';
import 'package:bloc_examples/products/bloc/products_bloc.dart';
import 'package:bloc_examples/products/data/product_services.dart';
import 'package:bloc_examples/products/models/category_model.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';

import '../helpers/create_test_product.dart';
import 'product_bloc_test.mocks.dart';

@GenerateMocks([ProductServices])
void main() {
  late MockProductServices mockApi;

  setUp(() {
    mockApi = MockProductServices();
  });

  blocTest<ProductsBloc, ProductState>(
    'loads products successfully',
    build: () {
      when(mockApi.fetchProducts(0, 10)).thenAnswer(
        (_) async => {
          'products': [createTestProduct().toJson()],
        },
      );

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(FetchProduct()),
    expect: () => [
      isA<ProductState>()
          .having((state) => state.status, 'status', ProductStatus.success)
          .having((state) => state.products.length, 'product count', 1)
          .having(
            (state) => state.products.first.title,
            'product title',
            'Test Product',
          )
          .having((state) => state.hasReachedMax, 'has reached max', true),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'appends the next page of products',
    build: () {
      when(mockApi.fetchProducts(0, 10)).thenAnswer(
        (_) async => {
          'products': List.generate(
            10,
            (i) => createTestProduct(
              id: i + 1,
              title: 'Product ${i + 1}',
            ).toJson(),
          ),
        },
      );

      when(mockApi.fetchProducts(10, 10)).thenAnswer(
        (_) async => {
          'products': [
            createTestProduct(id: 11, title: 'Product ${11}').toJson(),
          ],
        },
      );

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) async {
      bloc.add(FetchProduct());
      await Future<void>.delayed(Duration.zero);

      // Wait for the first request to finish before requesting page 2.
      await Future<void>.delayed(const Duration(milliseconds: 100));
      bloc.add(FetchProduct());
    },
    skip: 1,
    expect: () => [
      isA<ProductState>()
          .having((s) => s.products.length, 'product count', 11)
          .having((s) => s.hasReachedMax, 'last page', true),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'emits failure when fetching products fails',
    build: () {
      when(
        mockApi.fetchProducts(0, 10),
      ).thenThrow(Exception('Failed to fetch products'));

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(FetchProduct()),
    expect: () => [
      isA<ProductState>().having(
        (state) => state.status,
        'status',
        ProductStatus.failure,
      ),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'marks pagination complete when no products are returned',
    build: () {
      when(
        mockApi.fetchProducts(0, 10),
      ).thenAnswer((_) async => {'products': <Map<String, dynamic>>[]});

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(FetchProduct()),
    expect: () => [
      isA<ProductState>()
          .having((state) => state.status, 'status', ProductStatus.success)
          .having((state) => state.products.length, 'product count', 0)
          .having((state) => state.hasReachedMax, 'has reached max', true),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'loads categories successfully',
    build: () {
      when(mockApi.fetchCategories()).thenAnswer(
        (_) async => [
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
          {
            'slug': 'groceries',
            'name': 'Groceries',
            'url': 'https://dummyjson.com/products/category/groceries',
          },
        ],
      );

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(FetchCategories()),
    expect: () => [
      isA<ProductState>().having(
        (s) => s.status,
        'status',
        ProductStatus.categoryLoading,
      ),
      isA<ProductState>().having(
        (s) => s.status,
        'status',
        ProductStatus.categoryLoaded,
      ),
      isA<ProductState>()
          .having((s) => s.categories.length, 'category count', 3)
          .having((s) => s.categories.first.name, 'first category', 'Beauty'),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'loads products for a selected category',
    build: () {
      when(
        mockApi.fetchProductsbyCategory(
          category: 'beauty',
          start: 0,
          limit: 10,
        ),
      ).thenAnswer(
        (_) async => {
          'products': [
            createTestProduct(
              id: 1,
              title: 'Beauty Product',
              category: 'beauty',
            ).toJson(),
            createTestProduct(
              id: 2,
              title: 'Beauty Product 2',
              category: 'beauty',
            ).toJson(),
          ],
        },
      );

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(
      FetchProductsByCategory(
        CategoryModel(
          slug: 'beauty',
          name: 'beauty',
          url: 'https://dummyjson.com/products/category/beauty',
        ),
      ),
    ),
    expect: () => [
      // Loading state
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.categoryLoading)
          .having(
            (s) => s.selectedCategory?.name,
            'selected category',
            'beauty',
          ),

      // Loaded state
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.categoryLoaded)
          .having((s) => s.categoryProducts.length, 'product count', 2)
          .having(
            (s) => s.categoryProducts.first.title,
            'first product',
            'Beauty Product',
          )
          .having((s) => s.isLastCategoryProduct, 'last page', true),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'emits failure when fetching category products fails',
    build: () {
      when(
        mockApi.fetchProductsbyCategory(
          category: 'beauty',
          start: 0,
          limit: 10,
        ),
      ).thenThrow(Exception('Failed to fetch category products'));

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(
      FetchProductsByCategory(
        CategoryModel(
          slug: 'beauty',
          name: 'beauty',
          url: 'https://dummyjson.com/products/category/beauty',
        ),
      ),
    ),
    expect: () => [
      // Category changes, so loading is emitted first.
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.categoryLoading)
          .having(
            (s) => s.selectedCategory?.name,
            'selected category',
            'beauty',
          ),

      // The API exception is caught by the BLoC.
      isA<ProductState>().having(
        (s) => s.status,
        'status',
        ProductStatus.failure,
      ),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'searches products successfully',
    build: () {
      when(
        mockApi.searchProducts(search: 'phone', index: 0, limit: 10),
      ).thenAnswer(
        (_) async => {
          'products': [
            createTestProduct(
              id: 1,
              title: 'Phone',
              category: 'smartphones',
            ).toJson(),
            createTestProduct(
              id: 2,
              title: 'Phone Case',
              category: 'accessories',
            ).toJson(),
          ],
        },
      );

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(SearchProducts('phone')),
    wait: const Duration(milliseconds: 500),
    expect: () => [
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoading)
          .having((s) => s.searchQuery, 'search query', 'phone'),
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoaded)
          .having((s) => s.searchResults.length, 'result count', 2)
          .having((s) => s.searchResults.first.title, 'first result', 'Phone')
          .having((s) => s.isLastSearchProduct, 'last page', true),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'emits failure when searching products fails',
    build: () {
      when(
        mockApi.searchProducts(search: 'phone', index: 0, limit: 10),
      ).thenThrow(Exception('Failed to search products'));

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(SearchProducts('phone')),
    wait: const Duration(milliseconds: 500),
    expect: () => [
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoading)
          .having((s) => s.searchQuery, 'search query', 'phone'),
      isA<ProductState>().having(
        (s) => s.status,
        'status',
        ProductStatus.failure,
      ),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'trims whitespace from search query before API call',
    build: () {
      when(
        mockApi.searchProducts(search: 'phone', index: 0, limit: 10),
      ).thenAnswer(
        (_) async => {
          'products': [createTestProduct(title: 'Phone').toJson()],
        },
      );

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(SearchProducts('  phone  ')),
    wait: const Duration(milliseconds: 500),
    expect: () => [
      isA<ProductState>().having(
        (s) => s.status,
        'status',
        ProductStatus.searchLoading,
      ),
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoaded)
          .having((s) => s.searchQuery, 'query', 'phone'),
    ],
    verify: (_) {
      verify(
        mockApi.searchProducts(search: 'phone', index: 0, limit: 10),
      ).called(1);
    },
  );

  blocTest<ProductsBloc, ProductState>(
    'emits searchLoaded when search response is null',
    build: () {
      when(
        mockApi.searchProducts(search: 'phone', index: 0, limit: 10),
      ).thenAnswer((_) async => null);

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(SearchProducts('phone')),
    wait: const Duration(milliseconds: 500),
    expect: () => [
      isA<ProductState>().having(
        (s) => s.status,
        'status',
        ProductStatus.searchLoading,
      ),
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoaded)
          .having((s) => s.searchResults, 'results', isEmpty)
          .having((s) => s.isLastSearchProduct, 'isLastSearchProduct', true),
    ],
  );

  blocTest<ProductsBloc, ProductState>(
    'emits searchLoaded when search returns no products',
    build: () {
      when(
        mockApi.searchProducts(search: 'unknown', index: 0, limit: 10),
      ).thenAnswer((_) async => {'products': <Map<String, dynamic>>[]});

      return ProductsBloc(api: mockApi);
    },
    act: (bloc) => bloc.add(SearchProducts('unknown')),
    wait: const Duration(milliseconds: 500),
    expect: () => [
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoading)
          .having((s) => s.searchQuery, 'query', 'unknown'),
      isA<ProductState>()
          .having((s) => s.status, 'status', ProductStatus.searchLoaded)
          .having((s) => s.searchResults, 'results', isEmpty)
          .having((s) => s.isLastSearchProduct, 'isLastSearchProduct', true),
    ],
  );

  // blocTest<ProductsBloc, ProductState>(
  //   'does not call API for blank search query',
  //   build: () => ProductsBloc(api: mockApi),
  //   act: (bloc) => bloc.add(SearchProducts('   ')),
  //   expect: () => [
  //     isA<ProductState>()
  //         .having((s) => s.status, 'status', ProductStatus.searchLoaded)
  //         .having((s) => s.searchQuery, 'query', '')
  //         .having((s) => s.searchResults, 'results', isEmpty)
  //         .having((s) => s.isLastSearchProduct, 'isLastSearchProduct', true),
  //   ],
  //   verify: (_) {
  //     verifyNever(
  //       mockApi.searchProducts(
  //         search: anyNamed('search'),
  //         index: anyNamed('index'),
  //         limit: anyNamed('limit'),
  //       ),
  //     );
  //   },
  // );
}
