class ApiConfig {
  const ApiConfig._();

  /// Replace with your production API URL.
  /// Example: https://api.yourstore.com/api/v1
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://dummyjson.com',
  );

  static const Duration connectTimeout = Duration(seconds: 15);
  static const Duration receiveTimeout = Duration(seconds: 20);

  static const String supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const String supabaseKey = String.fromEnvironment('SUPABASE_KEY');

  static const String razorpayTestKey = String.fromEnvironment(
    'RAZORPAY_TEST_KEY',
  );
}
