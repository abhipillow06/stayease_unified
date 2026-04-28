import 'package:flutter/foundation.dart';

class AppConfig {
  // Mobile devices targeting local development servers use the exact LAN IP
  // 10.0.2.2 is the special alias for localhost in Android Emulator
  static const String mobileBackendIp = '10.0.2.2';
  static const int backendPort = 3000;

  /// Returns the base URL for reaching the Node.js backend.
  /// Automatically uses localhost if running on Flutter Web or Desktop,
  /// otherwise uses the specified backend IP.
  static String getBaseApiUrl() {
    if (kIsWeb || defaultTargetPlatform == TargetPlatform.windows || defaultTargetPlatform == TargetPlatform.macOS || defaultTargetPlatform == TargetPlatform.linux) {
      return 'http://127.0.0.1:$backendPort/api';
    } else {
      return 'http://$mobileBackendIp:$backendPort/api';
    }
  }
}
