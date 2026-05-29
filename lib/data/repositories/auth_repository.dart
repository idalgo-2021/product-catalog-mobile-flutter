// lib/data/repositories/auth_repository.dart
import '../models/api_models.dart';
import '../services/api_service.dart';
import '../services/auth_service.dart';

class AuthRepository {
  final ApiService _apiService;
  final AuthService _authService;

  AuthRepository(this._apiService, this._authService);

  Future<void> login(String email, String password) async {
    final response = await _apiService.post(
      '/auth/login',
      body: {'email': email, 'password': password},
      requiresAuth: false,
    );

    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }

    final tokens = TokenResponse.fromJson(data);
    await _authService.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,
      email: email,
    );
  }

  Future<void> register(String email, String password) async {
    await _apiService.post(
      '/auth/register',
      body: {'email': email, 'password': password},
      requiresAuth: false,
    );
  }

  Future<String> refreshToken() async {
    final oldRefreshToken = await _authService.getRefreshToken();
    if (oldRefreshToken == null) {
      throw Exception('No refresh token available');
    }

    final response = await _apiService.post(
      '/auth/refresh',
      body: {'refresh_token': oldRefreshToken},
      requiresAuth: false,
    );

    dynamic data = response;
    if (response is Map && response.containsKey('data')) {
      data = response['data'];
    }

    final tokens = TokenResponse.fromJson(data);

    // Сохраняем новые токены
    await _authService.saveTokens(
      accessToken: tokens.accessToken,
      refreshToken: tokens.refreshToken,        
    );

    return tokens.accessToken;
  }

  Future<void> logout() async {
    await _authService.clearTokens();
  }

  Future<bool> isLoggedIn() async {
    return await _authService.hasToken();
  }

  Future<String?> getCurrentEmail() async {
    return await _authService.getEmail();
  }
}