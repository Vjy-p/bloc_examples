import 'package:bloc_examples/cart/bloc/cart_bloc.dart';
import 'package:bloc_examples/cart/bloc/cart_event.dart';
import 'package:bloc_examples/cart/bloc/cart_state.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/products/views/product_details_screen.dart';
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

class FakeCartEvent extends Fake implements CartEvent {}

void main() {
  late MockWishlistBloc wishlistBloc;
  late MockCartBloc cartBloc;
  late ProductModel product;

  setUpAll(() {
    registerFallbackValue(FakeWishlistEvent());
    registerFallbackValue(FakeCartEvent());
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
      thumbnail: null,
      images: [],
      reviews: [],
      tags: [],
      quantity: 1,
    );

    when(() => wishlistBloc.state).thenReturn(const WishlistState());
    when(() => cartBloc.state).thenReturn(CartState());
  });

  Widget createWidget() {
    return MultiBlocProvider(
      providers: [
        BlocProvider<WishlistBloc>.value(value: wishlistBloc),
        BlocProvider<CartBloc>.value(value: cartBloc),
      ],
      child: MaterialApp(
        home: Scaffold(body: ProductDetailsScreen(product: product)),
      ),
    );
  }

  testWidgets('displays product details', (tester) async {
    await tester.pumpWidget(createWidget());

    expect(find.text('Test Product'), findsOneWidget);
    expect(find.text('Test Brand'), findsOneWidget);
    expect(find.text('4.5'), findsOneWidget);
    expect(find.text('\$99.99'), findsOneWidget);
    expect(find.text('Test product description'), findsOneWidget);
    expect(find.text('0 reviews'), findsOneWidget);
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

  testWidgets('dispatches UpdateProduct when Add to Cart is tapped', (
    tester,
  ) async {
    await tester.pumpWidget(createWidget());

    await tester.tap(find.text('ADD TO CART'));
    await tester.pump();

    verify(() => cartBloc.add(any(that: isA<UpdateProduct>()))).called(1);
  });
}
