// payment_state.dart

import 'package:equatable/equatable.dart';

import '../models/payment_history_model.dart';
import '../models/payment_model.dart';
import '../models/payment_status.dart';

class PaymentState extends Equatable {
  final PaymentStatus status;

  final bool isLoading;
  final bool isLoadingHistory;
  final bool isLoadingMore;

  final String errorMessage;

  final PaymentModel? payment;

  final String? currentPaymentId;
  final String? currentOrderId;

  final List<PaymentHistoryModel> payments;

  final bool hasMore;

  final int page;

  const PaymentState({
    this.status = PaymentStatus.created,
    this.isLoading = false,
    this.isLoadingHistory = false,
    this.isLoadingMore = false,
    this.errorMessage = '',
    this.payment,
    this.currentPaymentId,
    this.currentOrderId,
    this.payments = const [],
    this.hasMore = true,
    this.page = 1,
  });

  PaymentState copyWith({
    PaymentStatus? status,
    bool? isLoading,
    bool? isLoadingHistory,
    bool? isLoadingMore,
    String? errorMessage,
    PaymentModel? payment,
    String? currentPaymentId,
    String? currentOrderId,
    List<PaymentHistoryModel>? payments,
    bool? hasMore,
    int? page,

    // Useful when you need to explicitly clear nullable values.
    bool clearPayment = false,
    bool clearCurrentPaymentId = false,
    bool clearCurrentOrderId = false,
  }) {
    return PaymentState(
      status: status ?? this.status,
      isLoading: isLoading ?? this.isLoading,
      isLoadingHistory: isLoadingHistory ?? this.isLoadingHistory,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
      errorMessage: errorMessage ?? this.errorMessage,

      payment: clearPayment ? null : payment ?? this.payment,

      currentPaymentId: clearCurrentPaymentId
          ? null
          : currentPaymentId ?? this.currentPaymentId,

      currentOrderId: clearCurrentOrderId
          ? null
          : currentOrderId ?? this.currentOrderId,

      payments: payments ?? this.payments,
      hasMore: hasMore ?? this.hasMore,
      page: page ?? this.page,
    );
  }

  @override
  List<Object?> get props => [
    status,
    isLoading,
    isLoadingHistory,
    isLoadingMore,
    errorMessage,
    payment,
    currentPaymentId,
    currentOrderId,
    payments,
    hasMore,
    page,
  ];
}
