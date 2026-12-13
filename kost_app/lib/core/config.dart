import 'package:flutter/foundation.dart';

class AppConfig {
  // Jalankan dengan: flutter run --dart-define=API_URL=https://xxxx.ngrok-free.dev
  static const _override = String.fromEnvironment('API_URL');

  static String get baseUrl {
    if (_override.isNotEmpty) return _override;
    // Chrome -> localhost, emulator Android -> 10.0.2.2
    return kIsWeb ? 'http://localhost:8080' : 'http://10.0.2.2:8080';
  }
}