import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/orders/bloc/order_state.dart';
import 'package:bloc_examples/orders/models/order_status.dart';

import '../../../orders/data/order_repository.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository = OrderRepository();

  OrderBloc() : super(const OrderState()) {
    on<LoadOrders>((event, emit) async {
      final orders = await orderRepository.getOrders();
      DateTime newDate = DateTime.now();
      for (int index = 0; index < orders.length; index++) {
        final o = orders[index];
        int days = newDate.difference(o.createdAt).inDays;
        log("in days $days");
        if (days == 1) {
          if (o.dispatchedAt == null) {
            orders[index] = OrderSummary(
              id: o.id,
              products: o.products,
              status: OrderStatus.dispatched,
              createdAt: o.createdAt,
              dispatchedAt: newDate,
              total: o.total,
            );
          }
        } else if (days > 1) {
          if (o.outForDeliveredAt == null) {
            orders[index] = OrderSummary(
              id: o.id,
              products: o.products,
              status: OrderStatus.outForDelivery,
              createdAt: o.createdAt,
              outForDeliveredAt: newDate,
              total: o.total,
            );
          } else if (o.deliveredAt == null) {
            orders[index] = OrderSummary(
              id: o.id,
              products: o.products,
              status: OrderStatus.delivered,
              createdAt: o.createdAt,
              dispatchedAt: o.dispatchedAt,
              deliveredAt: newDate.add(Duration(hours: 1)),
              total: o.total,
            );
          }
        } else {
          if (o.status == OrderStatus.ordered) {
            orders[index] = OrderSummary(
              id: o.id,
              products: o.products,
              status: OrderStatus.confirmed,
              createdAt: o.createdAt,
              confirmedAt: newDate,
              total: o.total,
            );
          }
        }
      }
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
        status: OrderStatus.ordered,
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
