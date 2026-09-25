import 'package:bloc_examples/products/models/product_model.dart';
import 'package:bloc_examples/profile/models/profile_model.dart';
import 'package:equatable/equatable.dart';

abstract class PaymentEvent extends Equatable {
  const PaymentEvent();

  @override
  List<Object?> get props => [];
}

// ============================================================
// PAYMENT
// ============================================================

class StartPayment extends PaymentEvent {
  final ProfileModel? profile;
  final List<ProductModel> products;
  final double totalPrice;
  const StartPayment({
    required this.profile,
    required this.products,
    required this.totalPrice,
  });

  @override
  List<Object?> get props => [profile];
}

class RazorpayPaymentSuccess extends PaymentEvent {
  final String? paymentId;
  final String? orderId;
  final String? signature;

  const RazorpayPaymentSuccess({
    required this.paymentId,
    required this.orderId,
    required this.signature,
  });

  @override
  List<Object?> get props => [paymentId, orderId, signature];
}

class RazorpayPaymentFailure extends PaymentEvent {
  final String? message;

  const RazorpayPaymentFailure({this.message});

  @override
  List<Object?> get props => [message];
}

class RazorpayExternalWalletSelected extends PaymentEvent {
  final String walletName;

  const RazorpayExternalWalletSelected({required this.walletName});

  @override
  List<Object?> get props => [walletName];
}

// ============================================================
// STATUS
// ============================================================

class RefreshPaymentStatus extends PaymentEvent {
  const RefreshPaymentStatus();
}

class RecoverPendingPayment extends PaymentEvent {
  const RecoverPendingPayment();
}

class RetryPaymentStatus extends PaymentEvent {
  const RetryPaymentStatus();
}

// ============================================================
// CONNECTIVITY
// ============================================================

class ConnectivityRestored extends PaymentEvent {
  const ConnectivityRestored();
}

// ============================================================
// HISTORY
// ============================================================

class LoadPaymentHistory extends PaymentEvent {
  final bool refresh;

  const LoadPaymentHistory({this.refresh = true});

  @override
  List<Object?> get props => [refresh];
}

class LoadMorePayments extends PaymentEvent {
  const LoadMorePayments();
}
