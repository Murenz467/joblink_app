import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart' show kIsWeb, kReleaseMode;
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../core/config/app_config.dart';

class ApiClient {
  ApiClient({FlutterSecureStorage? storage})
      : _secureStorage = storage ??
            const FlutterSecureStorage(
              webOptions: WebOptions(
                dbName: 'joblink_secure',
                publicKey: 'joblink_web',
              ),
            ) {
    _dio = Dio(
      BaseOptions(
        baseUrl: AppConfig.apiBaseUrl,
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 15),
        headers: {'Content-Type': 'application/json'},
      ),
    );

    _dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await _readToken(_accessKey);
          if (token != null) {
            options.headers['Authorization'] = 'Bearer $token';
          }
          // Let Dio set multipart boundary — default json header breaks uploads.
          if (options.data is FormData) {
            options.headers.remove(Headers.contentTypeHeader);
          }
          handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            final refreshed = await _refreshToken();
            if (refreshed) {
              final opts = error.requestOptions;
              opts.headers['Authorization'] =
                  'Bearer ${await _readToken(_accessKey)}';
              final response = await _dio.fetch(opts);
              return handler.resolve(response);
            }
          }
          handler.next(error);
        },
      ),
    );
  }

  static const _accessKey = 'access_token';
  static const _refreshKey = 'refresh_token';
  static const _prefsAccessKey = 'joblink_access_token';
  static const _prefsRefreshKey = 'joblink_refresh_token';

  late final Dio _dio;
  final FlutterSecureStorage _secureStorage;

  Dio get dio => _dio;

  Future<String?> _readToken(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      return prefs.getString(
        key == _accessKey ? _prefsAccessKey : _prefsRefreshKey,
      );
    }
    return _secureStorage.read(key: key);
  }

  Future<void> _writeToken(String key, String value) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        key == _accessKey ? _prefsAccessKey : _prefsRefreshKey,
        value,
      );
      return;
    }
    await _secureStorage.write(key: key, value: value);
  }

  Future<void> _deleteToken(String key) async {
    if (kIsWeb) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(
        key == _accessKey ? _prefsAccessKey : _prefsRefreshKey,
      );
      return;
    }
    await _secureStorage.delete(key: key);
  }

  Future<void> saveTokens(String access, String refresh) async {
    await _writeToken(_accessKey, access);
    await _writeToken(_refreshKey, refresh);
  }

  Future<void> clearTokens() async {
    await _deleteToken(_accessKey);
    await _deleteToken(_refreshKey);
  }

  Future<bool> hasToken() async {
    final token = await _readToken(_accessKey);
    return token != null && token.isNotEmpty;
  }

  Future<bool> _refreshToken() async {
    final refresh = await _readToken(_refreshKey);
    if (refresh == null) return false;
    try {
      final response = await Dio().post(
        '${AppConfig.apiBaseUrl}/users/token/refresh/',
        data: {'refresh': refresh},
      );
      final access = response.data['access'] as String;
      await _writeToken(_accessKey, access);
      return true;
    } catch (_) {
      await clearTokens();
      return false;
    }
  }

  String extractError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        if (kReleaseMode && !kIsWeb) {
          return 'Cannot reach JobLink servers. Check your internet connection.';
        }
        if (kIsWeb) {
          return 'Cannot reach the server. In a terminal run:\n'
              'python manage.py runserver 127.0.0.1:8000\n'
              'Then restart the app in Chrome.';
        }
        return 'Cannot reach the server. Start the backend with '
            '"python manage.py runserver 0.0.0.0:8000".';
      case DioExceptionType.connectionError:
        if (kReleaseMode && !kIsWeb) {
          return 'Connection failed. Check your internet and try again.';
        }
        return kIsWeb
            ? 'Connection failed. Is Django running at http://127.0.0.1:8000 ?'
            : 'Connection failed. Is the backend running on port 8000?';
      default:
        break;
    }
    final status = e.response?.statusCode;
    if (status == 404) {
      return 'Could not load this page. Pull down to refresh.';
    }
    if (status == 415) {
      return 'Upload failed (invalid request format). Restart the app and try again.';
    }
    if (status == 503) {
      final data = e.response?.data;
      if (data is Map && data['error'] != null) {
        return data['error'].toString();
      }
    }
    final data = e.response?.data;
    if (data is Map) {
      if (data['error'] != null) return data['error'].toString();
      if (data['detail'] != null) return data['detail'].toString();
      final first = data.values.first;
      if (first is List && first.isNotEmpty) return first.first.toString();
      if (first is String) return first;
    }
    return e.message ?? 'Network error';
  }
}
