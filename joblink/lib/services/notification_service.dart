import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:dio/dio.dart';
import '../firebase_bootstrap.dart';
import '../models/app_notification.dart';
import 'api_client.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  if (kDebugMode) {
    debugPrint('FCM background: ${message.notification?.title}');
  }
}

class NotificationService {
  NotificationService(this._api);

  final ApiClient _api;
  void Function(RemoteMessage message)? onForegroundMessage;

  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic>) {
      if (data['results'] is List) return data['results'] as List;
    }
    return [];
  }

  Future<void> init() async {
    if (!isFirebaseConfigured) return;
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();
      final token = await messaging.getToken();
      if (token != null) {
        await _registerToken(token);
      }
      FirebaseMessaging.instance.onTokenRefresh.listen(_registerToken);
      FirebaseMessaging.onMessage.listen((message) {
        onForegroundMessage?.call(message);
      });
    } catch (_) {
      // FCM may be unavailable on web/dev — in-app notifications still work.
    }
  }

  Future<void> _registerToken(String token) async {
    try {
      await _api.dio.post('/notifications/fcm-token/', data: {'token': token});
    } on DioException {
      // Backend may be offline during dev; ignore silently.
    }
  }

  Future<List<AppNotificationModel>> getNotifications() async {
    try {
      final response = await _api.dio.get('/notifications/');
      return _asList(response.data)
          .map((e) => AppNotificationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<int> getUnreadCount() async {
    try {
      final response = await _api.dio.get('/notifications/unread-count/');
      final data = response.data as Map<String, dynamic>;
      return data['count'] as int? ?? 0;
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> markAsRead(int id) async {
    try {
      await _api.dio.post('/notifications/$id/read/');
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> markAllAsRead() async {
    try {
      await _api.dio.post('/notifications/read-all/');
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }
}
