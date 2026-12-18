import 'package:bloc_examples/cart/bloc/cart_bloc.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/cart/bloc/cart_state.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/products/views/products_screen.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_bloc.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_event.dart';
import 'package:bloc_examples/wishlist/bloc/wishlist_state.dart';
import 'package:bloc_test/bloc_test.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockWishlistBloc extends MockBloc<WishlistEvent, WishlistState>
    implements WishlistBloc {}

class MockCartBloc extends MockBloc<CartEvent, CartState> implements CartBloc {}

class FakeWishlistEvent extends Fake implements WishlistEvent {}

void main() {
  late MockWishlistBloc wishlistBloc;
  late MockCartBloc cartBloc;

  late ProductModel product;
  late List<ProductModel> products;

  setUpAll(() {
    registerFallbackValue(FakeWishlistEvent());
  });

  setUp(() {
    wishlistBloc = MockWishlistBloc();
    cartBloc = MockCartBloc();

    product = ProductModel(
      id: 1,
      title: 'Test Product',
      description: 'Test product description',
      price: 99.99,
      rating: 4.5,
      brand: 'Test Brand',
      thumbnail: '',
      images: [],
      reviews: [],
      tags: [],
      quantity: 1,
    );

    products = [product];

    when(() => wishlistBloc.state).thenReturn(const WishlistState());

    when(
      () => wishlistBloc.stream,
    ).thenAnswer((_) => const Stream<WishlistState>.empty());

    when(() => cartBloc.state).thenReturn(CartState());

    when(
      () => cartBloc.stream,
    ).thenAnswer((_) => const Stream<CartState>.empty());

    // Fix for the teardown error
    when(() => wishlistBloc.close()).thenAnswer((_) async {});
    when(() => cartBloc.close()).thenAnswer((_) async {});
  });

  tearDown(() async {
    await wishlistBloc.close();
    await cartBloc.close();
  });

  Widget createWidget({
    List<ProductModel>? productsOverride,
    void Function(ProductModel)? onProduct,
  }) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WishlistBloc>.value(value: wishlistBloc),
        BlocProvider<CartBloc>.value(value: cartBloc),
      ],
      child: MaterialApp(
        home: Scaffold(
          body: ProductsScreen(
            category: 'smartphones',
            products: productsOverride ?? products,
            onProduct: onProduct ?? (_) {},
          ),
        ),
      ),
    );
  }

  testWidgets('displays category title and product count', (tester) async {
    await tester.pumpWidget(createWidget());

    expect(find.text('SMARTPHONES'), findsOneWidget);
    expect(find.text('1 products'), findsOneWidget);
    expect(find.text('SORT'), findsOneWidget);
  });

  testWidgets('displays product details in the product card', (tester) async {
    await tester.pumpWidget(createWidget());

    expect(find.text('Test Product'), findsOneWidget);
    expect(find.text('Test Brand'), findsOneWidget);
    expect(find.text('\$100'), findsOneWidget);
  });

  testWidgets('calls onProduct when product card is tapped', (tester) async {
    ProductModel? selectedProduct;

    await tester.pumpWidget(
      createWidget(onProduct: (value) => selectedProduct = value),
    );

    // Scroll until the product title is visible.
    await tester.ensureVisible(find.text('Test Product'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Test Product'));
    await tester.pump();

    expect(selectedProduct, same(product));
  });

  testWidgets('displays empty product count when list is empty', (
    tester,
  ) async {
    await tester.pumpWidget(createWidget(productsOverride: []));

    expect(find.text('0 products'), findsOneWidget);
    expect(find.text('SMARTPHONES'), findsOneWidget);
    expect(find.text('Test Product'), findsNothing);
  });

  testWidgets('displays unsaved wishlist icon initially', (tester) async {
    await tester.pumpWidget(createWidget());

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
  });

  testWidgets('dispatches ToggleSaved when wishlist icon is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(createWidget());

    await tester.tap(find.byIcon(Icons.favorite_border));
    await tester.pump();

    verify(() => wishlistBloc.add(any(that: isA<ToggleSaved>()))).called(1);
  });
}
