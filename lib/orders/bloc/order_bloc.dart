import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/orders/bloc/order_state.dart';

import '../../../orders/data/order_repository.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository = OrderRepository();

  OrderBloc() : super(const OrderState()) {
    on<LoadOrders>((event, emit) async {
      final orders = await orderRepository.getOrders();
      emit(state.copyWith(orders: orders));
      log("load orders $orders");
    });
    on<PlaceOrder>((event, emit) async {
      final total = event.products.fold<double>(
        0,
        (sum, p) => sum + ((p.price ?? 0) * p.quantity),
      );
      final order = OrderSummary(
        id: 'NC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
        products: List.unmodifiable(event.products),
        status: 'PROCESSING',
        createdAt: DateTime.now(),
        total: total,
      );
      final orders = [order, ...state.orders];
      await orderRepository.saveOrders(orders);
      emit(state.copyWith(orders: orders));
      log("placed order $orders");
    });
    on<CancelOrder>((event, emit) async {
      final orders = state.orders.where((o) => o.id != event.id).toList();
      await orderRepository.saveOrders(orders);
      emit(state.copyWith(orders: orders));
    });
  }
}
