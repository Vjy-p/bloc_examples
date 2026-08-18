import '../../core/network/api_client.dart';

class CheckoutRepository {
  final ApiClient api;
  CheckoutRepository(this.api);

  Future<Map<String, dynamic>> validateCoupon(
    String code, {
    required double subtotal,
  }) async {
    final data = await api.post(
      '/coupons/validate',
      authenticated: true,
      body: {'code': code, 'subtotal': subtotal},
    );
    return Map<String, dynamic>.from(data as Map);
  }

  /// Creates a payment/order intent. The backend should return the gateway
  /// payload needed by the selected payment SDK (Razorpay, Stripe, etc.).
  Future<Map<String, dynamic>> createPaymentIntent({
    required double amount,
    required String currency,
    required String paymentMethod,
  }) async {
    final data = await api.post(
      '/payments/create-intent',
      authenticated: true,
      body: {
        'amount': amount,
        'currency': currency,
        'paymentMethod': paymentMethod,
      },
    );
    return Map<String, dynamic>.from(data as Map);
  }
}
