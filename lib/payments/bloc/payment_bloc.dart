// payment_bloc.dart

import 'dart:async';
import 'dart:developer';

import 'package:bloc/bloc.dart';
import 'package:bloc_examples/core/config/api_config.dart';
import 'package:bloc_examples/orders/data/order_repository.dart';
import 'package:bloc_examples/orders/data/payment_repository.dart';
import 'package:bloc_examples/orders/models/order_model.dart';
import 'package:bloc_examples/orders/models/order_status.dart';
import 'package:bloc_examples/payments/data/payment_services.dart';
import 'package:bloc_examples/payments/data/razorpay_services.dart';
import 'package:bloc_examples/products/models/product_model.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:uuid/uuid.dart';

import '../models/payment_model.dart';
import '../models/payment_status.dart';
import 'payment_event.dart';
import 'payment_state.dart';

class PaymentBloc extends Bloc<PaymentEvent, PaymentState> {
  PaymentBloc({PaymentServices? repository, RazorpayService? razorpayService})
    : _repository = repository ?? PaymentServices(),
      _razorpay = razorpayService ?? RazorpayService(),
      super(const PaymentState()) {
    on<StartPayment>(_onStartPayment);

    on<RazorpayPaymentSuccess>(_onRazorpaySuccess);

    on<RazorpayPaymentFailure>(_onRazorpayFailure);

    on<RazorpayExternalWalletSelected>(_onExternalWallet);

    on<RefreshPaymentStatus>(_onRefreshPaymentStatus);

    on<RecoverPendingPayment>(_onRecoverPendingPayment);

    on<RetryPaymentStatus>(_onRetryPaymentStatus);

    on<ConnectivityRestored>(_onConnectivityRestored);

    on<LoadPaymentHistory>(_onLoadPaymentHistory);

    on<LoadMorePayments>(_onLoadMorePayments);

    _razorpaySubscription = _razorpay.events.listen(_handleRazorpayEvent);

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen(
      _handleConnectivity,
    );

    add(const LoadPaymentHistory());
  }

  final PaymentServices _repository;

  final RazorpayService _razorpay;

  StreamSubscription? _razorpaySubscription;

  StreamSubscription? _connectivitySubscription;

  static const int pageSize = 20;

  final OrderRepository orderRepository = OrderRepository.instance;
  final PaymentRepository paymentRepository = PaymentRepository.instance;

  List<ProductModel> products = [];
  int totalPrice = 0;

  // ============================================================
  // START PAYMENT
  // ============================================================

  Future<void> _onStartPayment(
    StartPayment event,
    Emitter<PaymentState> emit,
  ) async {
    if (state.isLoading) {
      return;
    }

    emit(state.copyWith(isLoading: true, errorMessage: ''));

    totalPrice = (event.totalPrice * 100).toInt();
    log('total price $totalPrice');
    products = List.from(event.products);

    const String razorpayKey = ApiConfig.razorpayTestKey;

    try {
      if (event.profile != null) {
        final clientRequestId = const Uuid().v4();

        final response = await _repository.createPaymentOrder(
          amount: totalPrice,
          clientRequestId: clientRequestId,
        );
        log('create payment $response');

        final paymentJson = Map<String, dynamic>.from(
          response['payment'] as Map,
        );

        final payment = PaymentModel.fromJson(paymentJson);

        // final payment = PaymentModel(
        //   id: DateTime.now().microsecondsSinceEpoch.toString(),
        //   razorpayOrderId: orderID ?? "",
        //   razorpayPaymentId: null,
        //   amount: totalPrice,
        //   currency: "INR",
        //   status: PaymentStatus.pending,
        //   signature: null,
        //   errorCode: null,
        //   errorDescription: null,
        // );
        paymentRepository.savePayment(payment);

        emit(
          state.copyWith(
            payment: payment,
            currentPaymentId: payment.id,
            currentOrderId: payment.razorpayOrderId,
            status: PaymentStatus.checkoutStarted,
          ),
        );

        _razorpay.open(
          key: razorpayKey,
          orderId: payment.razorpayOrderId!,
          amount: totalPrice,
          name: event.profile?.name ?? '',
          email: event.profile?.email ?? '',
          phone: event.profile?.mobileNumber ?? '',
        );
      } else {
        emit(state.copyWith(errorMessage: 'Complete profile'));
      }
    } catch (e, stackTrace) {
      log('razorpay error', error: e, stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: PaymentStatus.failed,
          errorMessage: e.toString(),
        ),
      );
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  // ============================================================
  // RAZORPAY EVENTS
  // ============================================================

  void _handleRazorpayEvent(RazorpayEvent event) {
    log('razorpay event $event');

    if (event is RazorpaySuccessEvent) {
      add(
        RazorpayPaymentSuccess(
          paymentId: event.paymentId,
          orderId: event.orderId,
          signature: event.signature,
        ),
      );

      return;
    }

    if (event is RazorpayFailureEvent) {
      add(RazorpayPaymentFailure(message: event.message));
      log('payment verification error ${event.code} ${event.message}');
      return;
    }

    if (event is RazorpayExternalWalletEvent) {
      add(RazorpayExternalWalletSelected(walletName: event.walletName ?? ''));
    }
  }

  // ============================================================
  // RAZORPAY SUCCESS
  // ============================================================

  Future<void> _onRazorpaySuccess(
    RazorpayPaymentSuccess event,
    Emitter<PaymentState> emit,
  ) async {
    log('payment success ${event.signature} -- ${event.paymentId}');

    final paymentId = state.currentPaymentId;

    if (paymentId == null) {
      return;
    }

    emit(state.copyWith(status: PaymentStatus.pending, errorMessage: ''));

    try {
      paymentRepository.updatePayment(
        paymentId: paymentId,
        razorPaymentId: event.paymentId,
        razorOrderId: event.orderId,
        signature: event.signature,
      );

      // final order = OrderModel(
      //   id: 'NC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      //   products: List.unmodifiable(products),
      //   status: OrderStatus.ordered,
      //   createdAt: DateTime.now(),
      //   total: totalPrice / 100,
      // );
      // // final orders = [order, ...state.orders];
      // orderRepository.insertOrder(order);
      // // await orderRepository.saveOrders(orders);
      // products.clear();
      // totalPrice = 0;

      // add(const RefreshPaymentStatus());
      // emit(state.copyWith(status: PaymentStatus.captured));
      // return;

      final result = await _repository.verifyPayment(
        paymentId: paymentId,
        orderId: event.orderId!,
        razorpayPaymentId: event.paymentId ?? '',
        signature: event.signature!,
      );
      final serverStatus = result['status'];

      if (serverStatus == 'captured' || serverStatus == 'authorized') {
        emit(state.copyWith(status: PaymentStatus.captured));

        final order = OrderModel(
          id: 'NC-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
          products: List.unmodifiable(products),
          status: OrderStatus.ordered,
          createdAt: DateTime.now(),
          total: totalPrice / 100,
        );
        // final orders = [order, ...state.orders];
        orderRepository.insertOrder(order);
        // await orderRepository.saveOrders(orders);
        products.clear();
        totalPrice = 0;

        add(const RefreshPaymentStatus());
        emit(state.copyWith(status: PaymentStatus.captured));
        return;
      } else
      // if (serverStatus == 'authorized') {
      //   emit(state.copyWith(status: PaymentStatus.authorized));
      //   add(const RefreshPaymentStatus());
      //   return;
      // }
      if (serverStatus == 'failed') {
        emit(state.copyWith(status: PaymentStatus.failed));

        return;
      } else {
        emit(state.copyWith(status: PaymentStatus.pending));
        return;
      }
    } catch (e, stackTrace) {
      log('payment verification error', error: e, stackTrace: stackTrace);

      // Important:
      // We don't know whether payment succeeded.
      emit(
        state.copyWith(
          status: PaymentStatus.pending,
          errorMessage:
              'Payment submitted. '
              'We could not confirm the result.',
        ),
      );
    }
  }

  // ============================================================
  // RAZORPAY FAILURE
  // ============================================================

  Future<void> _onRazorpayFailure(
    RazorpayPaymentFailure event,
    Emitter<PaymentState> emit,
  ) async {
    try {
      log('payment failure ${event.message}');

      final paymentId = state.currentPaymentId;

      if (paymentId == null) {
        emit(
          state.copyWith(
            status: PaymentStatus.failed,
            errorMessage: event.message ?? 'Payment failed',
          ),
        );

        return;
      }

      paymentRepository.updatePayment(
        paymentId: paymentId,
        error: event.message,
      );

      // Don't blindly mark failed.

      emit(state.copyWith(status: PaymentStatus.pending));

      add(const RefreshPaymentStatus());

      emit(
        state.copyWith(
          errorMessage: event.message ?? 'Payment status is being checked.',
        ),
      );
      log('error razor pay ${event.message}');
    } catch (e, stackTree) {
      emit(
        state.copyWith(
          errorMessage: event.message ?? 'Payment status is being checked.',
        ),
      );
      log('error razor pay $e -- $stackTree. -- ${event.message}');
    }
  }

  // ============================================================
  // EXTERNAL WALLET
  // ============================================================

  void _onExternalWallet(
    RazorpayExternalWalletSelected event,
    Emitter<PaymentState> emit,
  ) {
    emit(
      state.copyWith(
        errorMessage:
            'External wallet selected: '
            '${event.walletName}',
      ),
    );
  }

  // ============================================================
  // REFRESH PAYMENT STATUS
  // ============================================================

  Future<void> _onRefreshPaymentStatus(
    RefreshPaymentStatus event,
    Emitter<PaymentState> emit,
  ) async {
    final paymentId = state.currentPaymentId;

    if (paymentId == null) {
      return;
    }

    try {
      // final result = await _repository.getPaymentStatus(paymentId);
      // emit(
      //   state.copyWith(
      //     payment: result,
      //     status: result.status,
      //     errorMessage: result.status == PaymentStatus.failed
      //         ? result.errorDescription ?? 'Payment failed'
      //         : '',
      //   ),
      // );

      final result = await paymentRepository.getPaymentById(paymentId);
      emit(
        state.copyWith(
          payment: result,
          status: result?.status,
          errorMessage: result?.errorDescription ?? '',
        ),
      );
    } catch (e, stackTrace) {
      log('payment status error', error: e, stackTrace: stackTrace);

      emit(
        state.copyWith(
          status: PaymentStatus.pending,
          errorMessage: 'Unable to check payment status.',
        ),
      );
    }
  }

  // ============================================================
  // APP RESUME
  // ============================================================

  Future<void> _onRecoverPendingPayment(
    RecoverPendingPayment event,
    Emitter<PaymentState> emit,
  ) async {
    if (state.status == PaymentStatus.pending ||
        state.status == PaymentStatus.authorized) {
      add(const RefreshPaymentStatus());
    }
  }

  // ============================================================
  // RETRY
  // ============================================================

  Future<void> _onRetryPaymentStatus(
    RetryPaymentStatus event,
    Emitter<PaymentState> emit,
  ) async {
    add(const RefreshPaymentStatus());
  }

  // ============================================================
  // CONNECTIVITY
  // ============================================================

  void _handleConnectivity(dynamic result) {
    if (result is List && result.isEmpty) {
      return;
    }

    add(const ConnectivityRestored());
  }

  Future<void> _onConnectivityRestored(
    ConnectivityRestored event,
    Emitter<PaymentState> emit,
  ) async {
    if (state.status == PaymentStatus.pending ||
        state.status == PaymentStatus.authorized) {
      add(const RefreshPaymentStatus());
    }
  }

  // ============================================================
  // LOAD PAYMENT HISTORY
  // ============================================================

  Future<void> _onLoadPaymentHistory(
    LoadPaymentHistory event,
    Emitter<PaymentState> emit,
  ) async {
    final bool refresh = event.refresh;

    if (refresh) {
      if (state.isLoadingHistory || state.isLoadingMore) {
        return;
      }

      emit(state.copyWith(isLoadingHistory: true, page: 1, hasMore: true));
    } else {
      if (state.isLoadingHistory || state.isLoadingMore || !state.hasMore) {
        return;
      }

      emit(state.copyWith(isLoadingMore: true));
    }

    try {
      final result = await _repository.getPaymentHistory(
        page: refresh ? 1 : state.page,
        limit: pageSize,
      );

      final newPayments = result.payments;

      final updatedPayments = refresh
          ? newPayments
          : [...state.payments, ...newPayments];

      emit(
        state.copyWith(
          payments: updatedPayments,
          hasMore: result.hasMore,
          page: newPayments.isNotEmpty
              ? (refresh ? 2 : state.page + 1)
              : state.page,
          isLoadingHistory: false,
          isLoadingMore: false,
        ),
      );
    } catch (e, stackTrace) {
      log('payment history error', error: e, stackTrace: stackTrace);

      emit(
        state.copyWith(
          isLoadingHistory: false,
          isLoadingMore: false,
          errorMessage: 'Unable to load payment history.',
        ),
      );
    }
  }

  Future<void> _onLoadMorePayments(
    LoadMorePayments event,
    Emitter<PaymentState> emit,
  ) async {
    add(const LoadPaymentHistory(refresh: false));
  }

  @override
  Future<void> close() {
    _razorpaySubscription?.cancel();
    _connectivitySubscription?.cancel();

    _razorpay.dispose();

    return super.close();
  }
}
