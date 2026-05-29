// lib/data/services/api_exceptions.dart

/// Базовое исключение для HTTP ошибок
class HttpException implements Exception {
  final int statusCode;
  final String message;
  final String? errorCode;
  final Map<String, dynamic>? errorDetails;

  HttpException({
    required this.statusCode,
    required this.message,
    this.errorCode,
    this.errorDetails,
  });

  @override
  String toString() {
    return 'HttpException(statusCode: $statusCode, message: $message, errorCode: $errorCode)';
  }
}

/// Исключение для неавторизованных запросов (401)
class UnauthorizedException extends HttpException {
  UnauthorizedException({
    super.message = 'Unauthorized',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 401,
        );
}

/// Исключение для запрещенных запросов (403)
class ForbiddenException extends HttpException {
  ForbiddenException({
    super.message = 'Forbidden',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 403,
        );
}

/// Исключение для неверного запроса (400)
class BadRequestException extends HttpException {
  BadRequestException({
    super.message = 'Bad Request',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 400,
        );
}

/// Исключение для несуществующего ресурса (404)
class NotFoundException extends HttpException {
  NotFoundException({
    super.message = 'Not Found',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 404,
        );
}

/// Исключение для конфликта (409)
class ConflictException extends HttpException {
  ConflictException({
    super.message = 'Conflict',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 409,
        );
}

/// Исключение для ошибок валидации (422)
class UnprocessableEntityException extends HttpException {
  UnprocessableEntityException({
    super.message = 'Unprocessable Entity',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 422,
        );
}

/// Исключение для слишком частых запросов (429)
class TooManyRequestsException extends HttpException {
  TooManyRequestsException({
    super.message = 'Too Many Requests',
    super.errorCode,
    super.errorDetails,
  }) : super(
          statusCode: 429,
        );
}

/// Исключение для внутренней ошибки сервера (5xx)
class ServerException extends HttpException {
  ServerException({
    required super.statusCode,
    super.message = 'Internal Server Error',
    super.errorCode,
    super.errorDetails,
  });
}

/// Исключение для недоступности сервера (сетевые ошибки)
class NetworkException implements Exception {
  final String message;
  NetworkException([this.message = 'Network error']);
  
  @override
  String toString() => 'NetworkException: $message';
}