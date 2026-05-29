// lib/core/config.dart
class AppConfig {
  // Base URL for the API
  static String get apiBaseUrl {
    // In a real app, you might want to use environment variables or a config file
    // For now, we'll use a constant. You can change this for different environments.
    return 'http://10.0.2.2:9000/api/v1';
  }
}