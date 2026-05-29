// lib/data/services/auth_service.dart
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:path_provider/path_provider.dart';
import '../repositories/auth_repository.dart';


// class AuthService {
class AuthService with ChangeNotifier {
  static const String _boxName = 'auth_box';

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _emailKey = 'user_email';

  AuthRepository? _authRepository;
  Box? _box;

  bool _isInitialized = false;
  bool get isInitialized => _isInitialized;

  Future<void> init() async {
    try {
      // For mobile platforms, we need to specify a directory for Hive boxes
      if (Platform.isIOS || Platform.isAndroid) {
        final dir = await getApplicationDocumentsDirectory();
        Hive.init(dir.path);
      } else {
        // For web, desktop, etc. we can use the default init
        Hive.initFlutter();
      }
      _box = await Hive.openBox(_boxName);
      _isInitialized = true;
      debugPrint('Hive Auth box opened successfully');
    } catch (e) {
      debugPrint('Error opening Hive box: $e');
      rethrow; // Rethrow to let the app know initialization failed
    }
  }

  void setAuthRepository(AuthRepository repository) {
    _authRepository = repository;
  }

  Future<void> saveTokens({
    required String accessToken,
    required String refreshToken,
    String? email,
  }) async {
    await _box?.put(_accessTokenKey, accessToken);
    await _box?.put(_refreshTokenKey, refreshToken);
    if (email != null) {
      await _box?.put(_emailKey, email);
    }
    notifyListeners();
  }

  Future<String?> getAccessToken() async {
    return _box?.get(_accessTokenKey);
  }

  Future<String?> getRefreshToken() async {
    return _box?.get(_refreshTokenKey);
  }

  Future<String?> getEmail() async {
    return _box?.get(_emailKey);
  }

  Future<void> clearTokens() async {
    await _box?.delete(_accessTokenKey);
    await _box?.delete(_refreshTokenKey);
    await _box?.delete(_emailKey);
    notifyListeners();
  }

  Future<bool> hasToken() async {
    final token = await getAccessToken();
    return token != null && token.isNotEmpty;
  }

  /// Автоматическое обновление access token
  Future<String?> refreshAccessToken() async {
    if (_authRepository == null) {
      debugPrint('AuthService: AuthRepository is not set!');
      return null;
    }

    try {
      return await _authRepository!.refreshToken();
    } catch (e) {
      debugPrint('AuthService: Refresh token failed: $e');
      await clearTokens();
      return null;
    }
  }
}