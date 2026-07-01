import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';

class ApiClient {
  late Dio _dio;

  ApiClient() {
    _dio = Dio(BaseOptions(
      baseUrl: 'https://flightsearch.flytoall.com/api',
      connectTimeout: const Duration(seconds: 45),
      receiveTimeout: const Duration(seconds: 120),
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
        'Origin': 'https://www.flytoall.com',
        'Referer': 'https://www.flytoall.com/',
      },
    ));

    // Add interceptors
    _dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // TODO: Add Auth Token if available
        return handler.next(options);
      },
      onResponse: (response, handler) {
        // Global response handling
        return handler.next(response);
      },
      onError: (DioException e, handler) {
        // Global error handling
        debugPrint('API ERROR [${e.requestOptions.path}]: ${e.message}');
        if (e.response != null) {
          debugPrint('API ERROR DATA: ${e.response?.data}');
        }
        return handler.next(e);
      },
    ));

    // Add built-in LogInterceptor to automatically log all requests and responses
    _dio.interceptors.add(LogInterceptor(
      request: true,
      requestHeader: true,
      requestBody: true,
      responseHeader: false,
      responseBody: true,
      error: true,
    ));
  }

  Dio get dio => _dio;
}
