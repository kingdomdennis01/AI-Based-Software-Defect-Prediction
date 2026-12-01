import 'package:dio/dio.dart';

import '../config/api_config.dart';
import '../models/prediction_history_item.dart';
import '../models/prediction_result.dart';
import '../network/http_adapter.dart';

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class ApiClient {
  ApiClient()
      : _dio = Dio(
          BaseOptions(
            baseUrl: ApiConfig.baseUrl,
            connectTimeout: const Duration(seconds: 12),
            receiveTimeout: const Duration(seconds: 30),
            headers: const {
              'Accept': 'application/json',
              'Content-Type': 'application/json',
            },
          ),
        ) {
    configureHttpAdapter(_dio);
  }

  final Dio _dio;
  String? _csrfToken;
  String _csrfHeader = 'X-CSRF-TOKEN';

  Future<void> refreshCsrf() async {
    final response = await _dio.get<Map<String, dynamic>>('/api/auth/csrf');
    final data = response.data ?? {};
    _csrfToken = data['token'] as String?;
    _csrfHeader = (data['headerName'] as String?) ?? 'X-CSRF-TOKEN';
  }

  Future<void> register({
    required String email,
    required String password,
  }) async {
    try {
      await _dio.post<Map<String, dynamic>>(
        '/api/auth/register',
        data: {'email': email, 'password': password},
      );
    } on DioException catch (error) {
      throw _toApiException(error, 'Registration failed');
    }
  }

  Future<void> login({
    required String email,
    required String password,
  }) async {
    try {
      await refreshCsrf();
      await _dio.post<Map<String, dynamic>>(
        '/api/auth/login',
        data: {'email': email, 'password': password},
        options: Options(headers: _csrfHeaders()),
      );
      await refreshCsrf();
    } on DioException catch (error) {
      throw _toApiException(error, 'Login failed');
    }
  }

  Future<void> logout() async {
    try {
      await refreshCsrf();
      await _dio.post<Map<String, dynamic>>(
        '/api/auth/logout',
        options: Options(headers: _csrfHeaders()),
      );
    } on DioException {
      // Session is cleared locally even if the server is unreachable.
    } finally {
      _csrfToken = null;
    }
  }

  Future<String?> currentEmail() async {
    try {
      final response = await _dio.get<Map<String, dynamic>>('/api/auth/me');
      return response.data?['email'] as String?;
    } on DioException {
      return null;
    }
  }

  Future<PredictionResult> predict(Map<String, double> features) async {
    try {
      if (_csrfToken == null) {
        await refreshCsrf();
      }
      final response = await _dio.post<Map<String, dynamic>>(
        '/api/predictions',
        data: {'features': features},
        options: Options(headers: _csrfHeaders()),
      );
      return PredictionResult.fromJson(response.data ?? {});
    } on DioException catch (error) {
      if (error.response?.statusCode == 403) {
        await refreshCsrf();
        final retry = await _dio.post<Map<String, dynamic>>(
          '/api/predictions',
          data: {'features': features},
          options: Options(headers: _csrfHeaders()),
        );
        return PredictionResult.fromJson(retry.data ?? {});
      }
      throw _toApiException(error, 'Prediction failed');
    }
  }

  Future<List<PredictionHistoryItem>> history() async {
    try {
      final response = await _dio.get<dynamic>('/api/predictions');
      final data = response.data;
      if (data is! List) {
        return [];
      }
      return data
          .whereType<Map>()
          .map((item) => PredictionHistoryItem.fromJson(
                Map<String, dynamic>.from(item),
              ))
          .toList();
    } on DioException catch (error) {
      throw _toApiException(error, 'Could not load prediction history');
    }
  }

  Map<String, String> _csrfHeaders() {
    if (_csrfToken == null) {
      return const {};
    }
    return {_csrfHeader: _csrfToken!};
  }

  ApiException _toApiException(DioException error, String fallback) {
    final data = error.response?.data;
    String message = fallback;

    if (data is Map && data['message'] is String) {
      message = data['message'] as String;
    } else if (error.type == DioExceptionType.connectionError ||
        error.type == DioExceptionType.connectionTimeout) {
      message =
          'Cannot reach the backend at ${ApiConfig.baseUrl}. Start Spring Boot and try again.';
    }

    return ApiException(message, statusCode: error.response?.statusCode);
  }
}
