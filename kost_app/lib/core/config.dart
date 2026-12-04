import 'package:flutter/foundation.dart';

class AppConfig {
  // Chrome -> localhost, emulator Android -> 10.0.2.2.
  // Untuk HP asli/demo, ganti ke URL ngrok (https://xxxx.ngrok-free.dev)
  static String get baseUrl =>
      kIsWeb ? 'http://localhost:8080' : 'http://10.0.2.2:8080';
}