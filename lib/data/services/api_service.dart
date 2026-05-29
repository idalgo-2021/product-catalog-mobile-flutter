// lib/data/services/api_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'auth_service.dart';
import '../models/api_models.dart';
import '../../core/config.dart';
import 'api_exceptions.dart';

class ApiService {
  final String baseUrl = AppConfig.apiBaseUrl;
  final AuthService _authService;

  bool _isRefreshing = false;

  ApiService(this._authService);

  Future<Map<String, String>> _getHeaders({bool requiresAuth = true}) async {
    final headers = {'Content-Type': 'application/json'};
    if (requiresAuth) {
      final token = await _authService.getAccessToken();
      if (token != null) {
        headers['Authorization'] = 'Bearer $token';
      }
    }
    return headers;
  }

  Future<dynamic> _safeRequest(
    Future<http.Response> Function() request, {
    bool requiresAuth = true,
  }) async {
    try {
      final response = await request();
      
      // Перехватываем 401 прямо здесь, так как http возвращает его обычным объектом
      if (response.statusCode == 401 && requiresAuth) {
        debugPrint('ApiService: Got 401, trying to refresh token...');
        final newToken = await _attemptTokenRefresh();
        if (newToken != null) {
          debugPrint('ApiService: Token refreshed successfully, retrying request...');
          // Повторяем запрос с обновленными заголовками (заголовки соберутся заново внутри функции request)
          final retryResponse = await request();
          return _processResponse(retryResponse);
        } else {
          // Если обновить токен не удалось, выкидываем ошибку авторизации
          throw UnauthorizedException(message: 'Session expired');
        }
      }
      
      return _processResponse(response);
    } on SocketException {
      throw NetworkException('Could not connect to server');
    } catch (e) {
      rethrow;
    }
  }

  Future<String?> _attemptTokenRefresh() async {
    if (_isRefreshing) {
      await Future.delayed(const Duration(milliseconds: 400));
      return await _authService.getAccessToken();
    }

    _isRefreshing = true;
    try {
      return await _authService.refreshAccessToken();
    } catch (e) {
      debugPrint('Token refresh failed: $e');
      await _authService.clearTokens();
      return null;
    } finally {
      _isRefreshing = false;
    }
  }

  dynamic _processResponse(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return response.body.isEmpty ? null : jsonDecode(response.body);
    } else {
      try {
        final errorJson = jsonDecode(response.body);
        final errorInfo = ErrorInfo.fromJson(errorJson['error'] ?? errorJson);
        switch (response.statusCode) {
          case 400:
            throw BadRequestException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          case 401:
            throw UnauthorizedException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          case 403:
            throw ForbiddenException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          case 404:
            throw NotFoundException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          case 409:
            throw ConflictException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          case 422:
            throw UnprocessableEntityException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          case 429:
            throw TooManyRequestsException(
              message: errorInfo.message,
              errorCode: errorInfo.code,
              errorDetails: errorJson['details'],
            );
          default:
            if (response.statusCode >= 500) {
              throw ServerException(
                statusCode: response.statusCode,
                message: errorInfo.message,
                errorCode: errorInfo.code,
                errorDetails: errorJson['details'],
              );
            } else {
              throw HttpException(
                statusCode: response.statusCode,
                message: errorInfo.message,
                errorCode: errorInfo.code,
              );
            }
        }
      } catch (e) {
        if (e is HttpException || e is NetworkException) rethrow;
        switch (response.statusCode) {
          case 400:
            throw BadRequestException(message: 'Bad Request');
          case 401:
            throw UnauthorizedException(message: 'Unauthorized');
          case 403:
            throw ForbiddenException(message: 'Forbidden');
          case 404:
            throw NotFoundException(message: 'Not Found');
          case 409:
            throw ConflictException(message: 'Conflict');
          case 422:
            throw UnprocessableEntityException(message: 'Unprocessable Entity');
          case 429:
            throw TooManyRequestsException(message: 'Too Many Requests');
          default:
            if (response.statusCode >= 500) {
              throw ServerException(
                statusCode: response.statusCode,
                message: 'Server error',
              );
            } else {
              throw HttpException(
                statusCode: response.statusCode,
                message: 'HTTP Error ${response.statusCode}',
              );
            }
        }
      }
    }
  }

  // Методы запросов
  Future<dynamic> get(String path, {bool requiresAuth = true}) =>
      _safeRequest(() async {
        final headers = await _getHeaders(requiresAuth: requiresAuth);
        return http.get(Uri.parse('$baseUrl$path'), headers: headers);
      }, requiresAuth: requiresAuth);

  Future<dynamic> post(String path, {dynamic body, bool requiresAuth = true}) =>
      _safeRequest(() async {
        final headers = await _getHeaders(requiresAuth: requiresAuth);
        return http.post(
          Uri.parse('$baseUrl$path'),
          headers: headers,
          body: body != null ? jsonEncode(body) : null,
        );
      }, requiresAuth: requiresAuth);

   Future<dynamic> patch(String path, {dynamic body, bool requiresAuth = true}) =>
       _safeRequest(() async {
         final headers = await _getHeaders(requiresAuth: requiresAuth);
         return http.patch(
           Uri.parse('$baseUrl$path'),
           headers: headers,
           body: body != null ? jsonEncode(body) : null,
         );
       }, requiresAuth: requiresAuth);
}