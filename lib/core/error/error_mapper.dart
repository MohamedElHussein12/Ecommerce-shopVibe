import 'package:dio/dio.dart';

import 'app_exception.dart';

/// Maps low-level [DioException] and generic errors into user-friendly [AppException]s.
class ErrorMapper {
  ErrorMapper._();

  static AppException map(Object error) {
    if (error is AppException) return error;

    if (error is DioException) {
      final statusCode = error.response?.statusCode;
      final serverMessage = _extractServerMessage(error.response?.data);

      switch (error.type) {
        case DioExceptionType.connectionTimeout:
        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
        case DioExceptionType.transformTimeout:
          return const AppException(
            'The request timed out. Please check your connection and try again.',
            isNetworkError: true,
          );
        case DioExceptionType.connectionError:
          return const AppException(
            'No internet connection. Please verify your network and try again.',
            isNetworkError: true,
          );
        case DioExceptionType.cancel:
          return const AppException('The request was cancelled.');
        case DioExceptionType.badCertificate:
          return const AppException('Secure connection failed. Please try again.');
        case DioExceptionType.badResponse:
          if (serverMessage != null && serverMessage.isNotEmpty) {
            return AppException(serverMessage, statusCode: statusCode);
          }
          return AppException(
            _defaultStatusMessage(statusCode),
            statusCode: statusCode,
          );
        case DioExceptionType.unknown:
          return AppException(
            serverMessage ?? 'Something went wrong. Please try again.',
            statusCode: statusCode,
            isNetworkError: true,
          );
      }
    }

    return const AppException('An unexpected error occurred. Please try again.');
  }

  static String? _extractServerMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      final message = data['message'] ?? data['error'];
      if (message is String && message.trim().isNotEmpty) {
        return message.trim();
      }
    }
    return null;
  }

  static String _defaultStatusMessage(int? statusCode) {
    return switch (statusCode) {
      400 => 'Invalid request. Please check your input.',
      401 => 'Invalid credentials or session expired.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested resource was not found.',
      429 => 'Too many requests. Please wait a moment and try again.',
      500 || 502 || 503 => 'Server is temporarily unavailable. Please try again later.',
      _ => 'Request failed${statusCode != null ? ' ($statusCode)' : ''}. Please try again.',
    };
  }
}
