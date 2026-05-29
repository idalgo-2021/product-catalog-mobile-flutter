// lib/ui/features/auth/auth_view_model.dart
import 'package:flutter/material.dart';
import '../../../data/repositories/auth_repository.dart';
import '../../../data/services/api_exceptions.dart';
import '../../../data/services/auth_service.dart';

class AuthViewModel extends ChangeNotifier {
  final AuthRepository _authRepository;
  final AuthService _authService;

  // AuthViewModel(this._authRepository);
  AuthViewModel(this._authRepository, this._authService) {
    // Слушаем изменения в AuthService. Если токены очищены — разлогиниваем в UI
    _authService.addListener(_handleAuthServiceChanges);
  }

  // Не забываем очистить подписку при удалении ViewModel
  @override
  void dispose() {
    _authService.removeListener(_handleAuthServiceChanges);
    super.dispose();
  }
  void _handleAuthServiceChanges() async {
    final hasToken = await _authService.hasToken();
    if (!hasToken && _isLoggedIn) {
      _isLoggedIn = false;
      _email = null;
      notifyListeners(); // ТРИГГЕР ДЛЯ UI: иконки пропадут, роутер сработает
    }
  }



  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  String? _email;
  String? get email => _email;

  bool _isServerUnavailable = false;
  bool get isServerUnavailable => _isServerUnavailable;

  /// Проверка текущего статуса авторизации
  Future<void> checkLoginStatus() async {
    _isLoggedIn = await _authRepository.isLoggedIn();
    
    if (_isLoggedIn) {
      _email = await _authRepository.getCurrentEmail(); // новый метод
    } else {
      _email = null;
    }
    
    notifyListeners();
  }

  /// Логин
  Future<void> login(String email, String password) async {
    _isLoading = true;
    _error = null;
    _isServerUnavailable = false;
    notifyListeners();

    try {
      await _authRepository.login(email, password);
      
      // Важно: обновляем email сразу после успешного логина
      _email = email;
      _isLoggedIn = true;
      
      debugPrint('AuthViewModel: Logged in as $email');
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('AuthViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('AuthViewModel: Server error: $e');
      } else {
        _error = e.toString();
        debugPrint('AuthViewModel: HTTP error: $e');
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('AuthViewModel: Login error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }


  /// Регистрация нового пользователя
  Future<void> register(String email, String password) async {
    _isLoading = true;
    _error = null;
    _isServerUnavailable = false;
    notifyListeners();

    try {
      // Вызываем метод регистрации из репозитория, который мы только что нашли
      await _authRepository.register(email, password);
      
      // После успешной регистрации автоматически авторизуем пользователя локально
      _email = email;
      _isLoggedIn = true;
      
      debugPrint('AuthViewModel: Registration successful for $email');
    } on HttpException catch (e) {
      if (e is NetworkException) {
        _isServerUnavailable = true;
        debugPrint('AuthViewModel: Network error: $e');
      } else if (e.statusCode >= 500) {
        _isServerUnavailable = true;
        debugPrint('AuthViewModel: Server error: $e');
      } else {
        _error = e.toString();
        debugPrint('AuthViewModel: HTTP error: $e');
      }
    } catch (e) {
      _error = e.toString();
      debugPrint('AuthViewModel: Registration error: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }




  Future<void> logout() async {
    await _authRepository.logout();
    _email = null;
    _isLoggedIn = false;
    notifyListeners();
  }

  void clearServerError() {
    _isServerUnavailable = false;
    _error = null;
    notifyListeners();
  }
}