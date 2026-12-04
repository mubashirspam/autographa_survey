import 'dart:developer';

import 'package:autographa_survey/utils/endpoints.dart';
import 'package:dio/dio.dart';
import '../config/environment_config.dart';
import 'api_response.dart';
import 'token_manager.dart';

/// HTTP client for the auth API (login, token refresh).
/// Survey calls go through survey_kit's SurveyApiClient.
class ApiHelper {
  static final Dio _dio = Dio(BaseOptions(
    baseUrl: EnvironmentConfig.baseUrl2, // auth API
    connectTimeout: const Duration(seconds: 30),
    receiveTimeout: const Duration(seconds: 30),
    headers: {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    },
  ));

  static String get baseUrl => _dio.options.baseUrl;

  static void initializeInterceptors() {
    // Add logging interceptor in development mode
    if (EnvironmentConfig.enableLogging) {
      _dio.interceptors.add(LogInterceptor(
        requestBody: true,
        responseBody: true,
      ));
    }

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add access token to request if available
          final accessToken = await TokenManager.getAccessToken();
          if (accessToken != null && accessToken.isNotEmpty) {
            options.headers['Authorization'] = 'Bearer $accessToken';
            if (EnvironmentConfig.enableLogging) {
              log('Token : $accessToken', name: 'API');
            }
          }

          return handler.next(options);
        },
        onResponse: (response, handler) {
          return handler.next(response);
        },
        onError: (DioException e, handler) async {
          // Handle 401 Unauthorized errors (token expired)
          if (e.response?.statusCode == 401) {
            final isTokenRefreshed = await _refreshToken();
            if (isTokenRefreshed) {
              // Retry the original request with new token
              return handler.resolve(await _retryRequest(e.requestOptions));
            }
          }
          return handler.next(e);
        },
      ),
    );
  }

  // Refresh token and return true if successful
  static Future<bool> _refreshToken() async {
    try {
      final refreshToken = await TokenManager.getRefreshToken();
      if (refreshToken == null) return false;

      final url = apiRefresh.startsWith('/') ? apiRefresh : '/$apiRefresh';
      final response = await _dio.post(
        url,
        data: {'refreshToken': refreshToken},
        options: Options(
          headers: {'Authorization': null},
        ), // Don't send old token
      );

      if (response.statusCode == 200 && response.data != null) {
        final data = response.data['data'] as Map<String, dynamic>;
        await TokenManager.saveTokens(
          accessToken: data['accessToken'],
          refreshToken: data['refreshToken'],
        );
        log('Token refreshed successfully', name: 'API');
        return true;
      }
      return false;
    } catch (e) {
      log('Token refresh failed: $e', name: 'API');
      return false;
    }
  }

  // Retry a failed request with new token
  static Future<Response> _retryRequest(RequestOptions requestOptions) async {
    final accessToken = await TokenManager.getAccessToken();
    final options = Options(
      method: requestOptions.method,
      headers: requestOptions.headers,
    );
    options.headers!['Authorization'] = 'Bearer $accessToken';

    return _dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  static Future<ApiResponse<T>> post<T>(String endpoint, dynamic data) async {
    final url = endpoint.startsWith('/') ? endpoint : '/$endpoint';
    log('POST ${baseUrl + url}', name: 'API');
    try {
      final response = await _dio.post(url, data: data);

      return ApiResponse.success(response.data);
    } on DioException catch (e) {
      return ApiResponse.error(_handleDioError(e));
    } catch (e) {
      return ApiResponse.error('An unexpected error occurred: $e');
    }
  }

  static String _handleDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return 'Connection timed out. Please check your internet connection.';
      case DioExceptionType.badResponse:
        final statusCode = e.response?.statusCode;
        final body = e.response?.data;
        final message = body is Map && body['message'] != null
            ? body['message']
            : 'Server error occurred';
        return 'Error $statusCode: $message';
      case DioExceptionType.cancel:
        return 'Request was cancelled';
      case DioExceptionType.connectionError:
        return 'No internet connection';
      default:
        return 'Network error occurred';
    }
  }
}
