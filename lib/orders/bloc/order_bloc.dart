import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/orders/bloc/order_event.dart';
import 'package:bloc_examples/orders/bloc/order_state.dart';
import 'package:bloc_examples/orders/models/order_model.dart';
import 'package:bloc_examples/orders/models/order_status.dart';

import '../../../orders/data/order_repository.dart';

class OrderBloc extends Bloc<OrderEvent, OrderState> {
  final OrderRepository orderRepository = OrderRepository.instance;

  OrderBloc() : super(const OrderState()) {
    on<LoadOrders>((event, emit) async {
      final orders = await orderRepository.getOrders();
      DateTime newDate = DateTime.now();
      for (int index = 0; index < orders.length; index++) {
        final o = orders[index];
        int hours = newDate.difference(o.createdAt).inHours;
        // log("in hours $hours");
        DateTime confirmed =
            o.confirmedAt ?? o.createdAt.add(const Duration(minutes: 2));
        DateTime dispatched =
            o.dispatchedAt ??
            o.createdAt.add(const Duration(hours: 11, minutes: 50));

        DateTime rawOutForDelivery =
            o.outForDeliveredAt ??
            o.createdAt.add(const Duration(hours: 23, minutes: 40));
        DateTime outForDelivery = _adjustToWorkingHours(rawOutForDelivery);
        DateTime delivered =
            o.deliveredAt ?? _adjustDeliveryHours(outForDelivery, o.createdAt);

        if (hours > 25) {
          orders[index] = OrderModel(
            id: o.id,
            products: o.products,
            status: OrderStatus.delivered,
            createdAt: o.createdAt,
            confirmedAt: confirmed,
            dispatchedAt: dispatched,
            outForDeliveredAt: outForDelivery,
            deliveredAt: delivered,
            total: o.total,
          );
          await orderRepository.updateOrder(orders[index]);
        } else if (hours >= 24) {
          orders[index] = OrderModel(
            id: o.id,
            products: o.products,
            status: OrderStatus.outForDelivery,
            createdAt: o.createdAt,
            confirmedAt: confirmed,
            dispatchedAt: dispatched,
            outForDeliveredAt: outForDelivery,
            total: o.total,
          );
          await orderRepository.updateOrder(orders[index]);
        } else if (hours >= 12) {
          orders[index] = OrderModel(
            id: o.id,
            products: o.products,
            status: OrderStatus.dispatched,
            createdAt: o.createdAt,
            confirmedAt: confirmed,
            dispatchedAt: dispatched,
            total: o.total,
          );
          await orderRepository.updateOrder(orders[index]);
        } else if (hours <= 1) {
          orders[index] = OrderModel(
            id: o.id,
            products: o.products,
            status: OrderStatus.confirmed,
            createdAt: o.createdAt,
            confirmedAt: confirmed,
            total: o.total,
          );
          await orderRepository.updateOrder(orders[index]);
        }
      }

      emit(state.copyWith(orders: orders));
      log('load orders $orders');
    });
    // on<PlaceOrder>((event, emit) async {
    //   final total = event.products.fold<double>(
    //     0,
    //     (sum, p) => sum + ((p.price ?? 0) * p.quantity),
    //   );
    //   final order = OrderModel(
    //     id: 'NC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
    //     products: List.unmodifiable(event.products),
    //     status: OrderStatus.ordered,
    //     createdAt: DateTime.now(),
    //     total: total,
    //   );
    //   final orders = [order, ...state.orders];
    //   await orderRepository.insertOrder(order);
    //   // await orderRepository.saveOrders(orders);
    //   emit(state.copyWith(orders: orders));
    //   log("placed order $orders");
    // });
    on<CancelOrder>((event, emit) async {
      final orders = state.orders.where((o) => o.id != event.id).toList();
      await orderRepository.deleteOrderById(event.id);
      // await orderRepository.saveOrders(orders);
      emit(state.copyWith(orders: orders));
    });
  }

  DateTime _adjustToWorkingHours(DateTime time) {
    if (time.hour < 8) {
      return DateTime(time.year, time.month, time.day, 8, 0);
    }
    if (time.hour >= 14) {
      final nextDay = time.add(const Duration(days: 1));
      return DateTime(nextDay.year, nextDay.month, nextDay.day, 8, 0);
    }
    return time;
  }

  DateTime _adjustDeliveryHours(DateTime? time, DateTime createdAt) {
    if (time != null) {
      return time.add(const Duration(hours: 1, minutes: 6));
    } else {
      final date = createdAt.add(const Duration(hours: 24, minutes: 46));
      return date;
    }
  }
}
