import 'package:dio/dio.dart';

class ApiService {
  static const String apiBaseUrl = 'http://localhost:3000/api/v1';

  late final Dio _dio;

  ApiService({Dio? dio}) {
    _dio = dio ??
        Dio(
          BaseOptions(
            baseUrl: apiBaseUrl,
            headers: {
              'Content-Type': 'application/json',
            },
          ),
        );
  }

  Future<void> placeOrder(String symbol, int qty, String side) async {
    await _dio.post(
      '/orders',
      data: {
        'symbol': symbol,
        'qty': qty,
        'side': side,
      },
    );
  }
}
