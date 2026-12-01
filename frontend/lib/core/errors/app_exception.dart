import 'package:dio/dio.dart';
import 'package:flutter/widgets.dart';

import '../../l10n/app_localizations_context.dart';

enum AppErrorKind {
  network,
  unauthorized,
  forbidden,
  validation,
  notFound,
  conflict,
  server,
  unknown,
}

class AppException implements Exception {
  const AppException({
    required this.kind,
    required this.message,
    this.statusCode,
    this.fieldErrors = const {},
  });

  final AppErrorKind kind;
  final String message;
  final int? statusCode;
  final Map<String, String> fieldErrors;

  factory AppException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    final data = error.response?.data;
    final serverMessage = data is Map ? data['message'] : null;
    final message = serverMessage is String && serverMessage.trim().isNotEmpty
        ? serverMessage
        : _fallbackMessage(error, statusCode);
    final fieldErrors = <String, String>{};

    if (data is Map && data['fieldErrors'] is Map) {
      (data['fieldErrors'] as Map).forEach((key, value) {
        if (key is String && value is String) fieldErrors[key] = value;
      });
    }

    return AppException(
      kind: _errorKind(error, statusCode),
      message: message,
      statusCode: statusCode,
      fieldErrors: Map.unmodifiable(fieldErrors),
    );
  }

  static AppException? fromObject(Object error) {
    if (error is AppException) return error;
    if (error is DioException) {
      final mapped = error.error;
      return mapped is AppException ? mapped : AppException.fromDio(error);
    }
    return null;
  }

  static AppErrorKind _errorKind(DioException error, int? statusCode) {
    if (statusCode == null) return AppErrorKind.network;
    return switch (statusCode) {
      401 => AppErrorKind.unauthorized,
      403 => AppErrorKind.forbidden,
      400 || 422 => AppErrorKind.validation,
      404 => AppErrorKind.notFound,
      409 => AppErrorKind.conflict,
      >= 500 => AppErrorKind.server,
      _ => AppErrorKind.unknown,
    };
  }

  static String _fallbackMessage(DioException error, int? statusCode) {
    if (statusCode == null) {
      return switch (error.type) {
        DioExceptionType.connectionTimeout ||
        DioExceptionType.sendTimeout ||
        DioExceptionType.receiveTimeout =>
          'The request timed out. Check your connection and try again.',
        _ =>
          'Unable to reach the service. Check your connection and try again.',
      };
    }

    return switch (statusCode) {
      401 => 'Your session is invalid or has expired.',
      403 => 'You do not have permission to perform this action.',
      404 => 'The requested information could not be found.',
      409 => 'This request conflicts with existing data.',
      >= 500 => 'The service is temporarily unavailable. Try again later.',
      _ => 'The request could not be completed.',
    };
  }

  @override
  String toString() => message;
}

String localizedErrorMessage(
  BuildContext context,
  Object? error, {
  required String fallback,
}) {
  if (error == null) return fallback;
  final exception = AppException.fromObject(error);
  if (exception == null) return fallback;

  final l10n = context.l10n;
  return switch (exception.kind) {
    AppErrorKind.network => l10n.networkError,
    AppErrorKind.unauthorized => l10n.unauthorizedError,
    AppErrorKind.forbidden => l10n.forbiddenError,
    AppErrorKind.validation => l10n.genericError,
    AppErrorKind.notFound => l10n.notFoundError,
    AppErrorKind.conflict => l10n.conflictError,
    AppErrorKind.server => l10n.serverError,
    AppErrorKind.unknown => l10n.genericError,
  };
}
