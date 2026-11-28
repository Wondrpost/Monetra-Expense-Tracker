import 'package:flutter/foundation.dart';

/// Resolves the backend base URL per platform.
///
/// - Web/Chrome       -> http://localhost:8000
/// - Android emulator -> http://10.0.2.2:8000 (host loopback alias)
class ApiConfig {
  ApiConfig._();

  static String get baseUrl {
    if (kIsWeb) return 'http://localhost:8000';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    // iOS simulator / desktop can reach the host directly.
    return 'http://localhost:8000';
  }
}
