import 'package:flutter/foundation.dart'
    show kIsWeb, kReleaseMode, defaultTargetPlatform;
import 'package:flutter/material.dart' show TargetPlatform;

/// API base URL — picked automatically per platform unless overridden.
///
/// | Platform              | Default URL                          |
/// |-----------------------|--------------------------------------|
/// | Release (APK/AAB)     | Railway production API               |
/// | Chrome / Web (debug)  | `http://127.0.0.1:8000/api`          |
/// | Android emulator      | `http://10.0.2.2:8000/api`           |
///
/// Override: `flutter run --dart-define=API_BASE_URL=https://your-app.up.railway.app/api`
class AppConfig {
  static const String _envUrl = String.fromEnvironment('API_BASE_URL');

  /// Production Railway URL — set via `--dart-define=PRODUCTION_API_URL=...` when building.
  static const String productionApiBaseUrl = String.fromEnvironment(
    'PRODUCTION_API_URL',
    defaultValue: '',
  );

  /// Default live backend (Railway).
  static const String defaultProductionApi =
      'https://web-production-92a178.up.railway.app/api';

  static String get apiBaseUrl {
    if (_envUrl.isNotEmpty) return _envUrl;
    if (productionApiBaseUrl.isNotEmpty) return productionApiBaseUrl;
    // Release APK/AAB on a real phone must not use localhost or 10.0.2.2.
    if (kReleaseMode) return defaultProductionApi;
    if (kIsWeb) return 'http://127.0.0.1:8000/api';
    if (defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000/api';
    }
    return 'http://127.0.0.1:8000/api';
  }

  static const String brandColor = '#00A651';
  static const double defaultLat = -1.9441;
  static const double defaultLon = 30.0619;
  static const String defaultDistrict = 'Gasabo';
}
