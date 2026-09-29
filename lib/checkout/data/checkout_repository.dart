import 'package:bloc_examples/core/network/dio_client.dart';
import 'package:dio/dio.dart';

class CheckoutRepository {
  CheckoutRepository({Dio? api}) : _api = api ?? DioClient.instance.dio;

  final Dio _api;

  Future<Map<String, dynamic>> validateCoupon(
    String code, {
    required double subtotal,
  }) async {
    final data = await _api.post(
      '/coupons/validate',
      data: {'code': code, 'subtotal': subtotal},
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
    final data = await _api.post(
      '/payments/create-intent',
      data: {
        'amount': amount,
        'currency': currency,
        'paymentMethod': paymentMethod,
      },
    );
    return Map<String, dynamic>.from(data as Map);
  }
}
