import 'screenshot_demo.dart';
import '../l10n/failure_text.dart';
import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../error/exceptions.dart';
import '../utils/app_logger.dart';
import 'app_identity.dart';

/// API client for making HTTP requests
class ApiClient {
  /// Dio instance
  final Dio dio;

  /// Secure storage for storing tokens
  final FlutterSecureStorage secureStorage;

  /// Base URL for the API
  static const String baseUrl = 'https://www.ajiriwa.net/api/v1';

  /// Token key for secure storage
  static const String tokenKey = 'auth_token';

  /// Selected candidate ID key for secure storage
  static const String candidateIdKey = 'selected_candidate_id';

  // Stream that fires when a 401 Unauthorized response is received.
  // AuthBloc subscribes to this to trigger automatic logout.
  static final StreamController<void> _unauthorizedController =
      StreamController<void>.broadcast();
  static Stream<void> get unauthorizedStream => _unauthorizedController.stream;

  /// The app's language code ('sw' or 'en'), sent with every request so the server can write
  /// its AI-generated text in it. Null sends nothing.
  final String Function()? languageCode;

  /// Constructor
  ApiClient({
    required this.dio,
    required this.secureStorage,
    this.languageCode,
  }) {
    dio.options.baseUrl = baseUrl;
    dio.options.headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };

    // Store screenshots only: neutral demo employers instead of real brands (see screenshot_demo.dart)
    if (screenshotDemo) {
      dio.interceptors.add(InterceptorsWrapper(onResponse: (response, handler) {
        response.data = demoize(response.data);
        handler.next(response);
      }));
    }

    // Add interceptor for authentication and multi-profile support
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          // Add auth token
          final token = await secureStorage.read(key: tokenKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }

          // Counting daily app users on the server (anonymous install id, platform, version)
          options.headers.addAll(AppIdentity.current);

          final language = languageCode?.call();
          if (language != null && language.isNotEmpty) {
            options.headers['X-App-Language'] = language;
          }

          // Add selected candidate ID if not already present in query parameters
          if (!options.queryParameters.containsKey('candidate_id')) {
            final candidateId = await secureStorage.read(key: candidateIdKey);
            if (candidateId != null) {
              options.queryParameters['candidate_id'] = candidateId;
            }
          }

          return handler.next(options);
        },
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            // Broadcast unauthorized event so AuthBloc can trigger logout
            _unauthorizedController.add(null);
          }
          return handler.next(error);
        },
      ),
    );
  }

  /// Make a GET request
  Future<dynamic> get(String path, {Map<String, dynamic>? queryParameters}) async {
    try {
      final response = await dio.get(
        path,
        queryParameters: queryParameters,
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a POST request
  Future<dynamic> post(
    String path, {
    dynamic data,
    Map<String, dynamic>? headers,
    Duration? receiveTimeout,
    /// Upload progress (bytes sent, total) for file uploads.
    void Function(int sent, int total)? onSendProgress,
  }) async {
    try {
      final response = await dio.post(
        path,
        data: data,
        options: (headers != null || receiveTimeout != null)
            ? Options(headers: headers, receiveTimeout: receiveTimeout)
            : null,
        onSendProgress: onSendProgress,
      );
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a PUT request
  Future<dynamic> put(String path, {dynamic data}) async {
    try {
      appLogger.d('PUT $path', error: data);
      final response = await dio.put(path, data: data);
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Make a DELETE request
  Future<dynamic> delete(String path, {dynamic data}) async {
    try {
      final response = await dio.delete(path, data: data);
      return _handleResponse(response);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  /// Handle response
  dynamic _handleResponse(Response? response) {
    if (response == null) return null;

    // Any 2xx is success. Only 200/201 were accepted: the events endpoint's 202 Accepted read as a
    // server error, so the activity tracker kept re-sending batches the server had stored.
    final status = response.statusCode ?? 0;
    if (status >= 200 && status < 300) return response.data;

    switch (response.statusCode) {
      case 200:
      case 201:
        return response.data;
      case 400:
      case 422:
        String errorMessage = response.statusCode == 400 ? FailureText.localize('Bad request') : FailureText.localize('Validation failed');
        if (response.data is Map) {
          if (response.data.containsKey('message')) {
            errorMessage = response.data['message'];
          }
          if (response.data.containsKey('errors') && response.data['errors'] is Map) {
            final errors = response.data['errors'] as Map;
            if (errors.isNotEmpty) {
              final firstField = errors.keys.first;
              final fieldErrors = errors[firstField];
              if (fieldErrors is List && fieldErrors.isNotEmpty) {
                errorMessage = fieldErrors.first.toString();
              }
            }
          }
        }
        throw ServerException(errorMessage);
      case 401:
        throw AuthException('Unauthorized');
      case 402:
        throw ServerException(_bodyMessage(response.data) ?? FailureText.localize('Payment required'));
      case 403:
        // The plan-gate answers differ by feature: some send can_upgrade, some an error code.
        final body = response.data;
        if (body is Map &&
            (body['can_upgrade'] == true ||
                const {'subscription required', 'subscription_required'}
                    .contains(body['error']?.toString().toLowerCase()))) {
          throw FeatureLockedException(
            _bodyMessage(body) ?? FailureText.localize("This isn't included in your current plan."),
            body['reason']?.toString(),
          );
        }
        throw AuthException('Forbidden');
      case 404:
        throw ServerException(FailureText.localize('Not found'));
      case 500:
      default:
        throw ServerException(_bodyMessage(response.data) ?? FailureText.localize('Server error'));
    }
  }

  /// A human-readable `message` from a JSON error body, if there is one.
  String? _bodyMessage(dynamic body) {
    if (body is Map && body['message'] is String && (body['message'] as String).trim().isNotEmpty) {
      return body['message'] as String;
    }
    return null;
  }

  /// Handle error
  Exception _handleError(DioException error) {
    appLogger.e(
      'HTTP ${error.requestOptions.method} ${error.requestOptions.uri}',
      error: error.message,
    );

    if (error.type == DioExceptionType.connectionTimeout ||
        error.type == DioExceptionType.receiveTimeout ||
        error.type == DioExceptionType.sendTimeout) {
      return NetworkException(FailureText.localize('Connection timeout'));
    } else if (error.type == DioExceptionType.connectionError) {
      return NetworkException(FailureText.localize('No internet connection'));
    } else if (error.response != null) {
      try {
        final result = _handleResponse(error.response!);
        if (result == null) return ServerException('Empty response');
        return ServerException(FailureText.localize('Server error'));
      } catch (e) {
        if (e is ServerException) return e;
        if (e is AuthException) return e; // includes FeatureLockedException
        return ServerException('Server error: ${e.toString()}');
      }
    } else {
      return ServerException('Unknown error: ${error.message}');
    }
  }

  /// Save token to secure storage
  Future<void> saveToken(String token) async {
    await secureStorage.write(key: tokenKey, value: token);
  }

  /// Get token from secure storage
  Future<String?> getToken() async {
    return await secureStorage.read(key: tokenKey);
  }

  /// Delete token from secure storage
  Future<void> deleteToken() async {
    await secureStorage.delete(key: tokenKey);
  }
}
