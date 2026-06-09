import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../services/api_client.dart';
import '../services/auth_service.dart';
import '../services/auth_exception.dart';
import '../services/job_service.dart';
import '../services/location_service.dart';
import '../services/notification_service.dart';
import '../services/chat_service.dart';
import '../services/admin_service.dart';
import '../services/upload_service.dart';
import '../services/user_service.dart';

final apiClientProvider = Provider<ApiClient>((ref) => ApiClient());

final authServiceProvider = Provider<AuthService>(
  (ref) => AuthService(ref.watch(apiClientProvider)),
);

final jobServiceProvider = Provider<JobService>(
  (ref) => JobService(ref.watch(apiClientProvider)),
);

final locationServiceProvider = Provider<LocationService>(
  (ref) => LocationService(),
);

final notificationServiceProvider = Provider<NotificationService>(
  (ref) => NotificationService(ref.watch(apiClientProvider)),
);

final adminServiceProvider = Provider<AdminService>(
  (ref) => AdminService(ref.watch(apiClientProvider)),
);

final uploadServiceProvider = Provider<UploadService>(
  (ref) => UploadService(ref.watch(apiClientProvider)),
);

final userServiceProvider = Provider<UserService>(
  (ref) => UserService(ref.watch(apiClientProvider)),
);

final chatServiceProvider = Provider<ChatService>(
  (ref) => ChatService(ref.watch(apiClientProvider)),
);

/// Refreshed when the bell is shown or notifications screen updates.
final unreadNotificationCountProvider =
    FutureProvider.autoDispose<int>((ref) async {
  return ref.read(notificationServiceProvider).getUnreadCount();
});

final localeProvider =
    StateNotifierProvider<LocaleNotifier, Locale>((ref) => LocaleNotifier());

class OnboardingNotifier {
  static const _key = 'onboarding_seen';

  Future<bool> hasSeenOnboarding() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_key) ?? false;
  }

  Future<void> markOnboardingSeen() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_key, true);
  }
}

final onboardingProvider = Provider<OnboardingNotifier>((ref) {
  return OnboardingNotifier();
});

class LocaleNotifier extends StateNotifier<Locale> {
  LocaleNotifier() : super(const Locale('en')) {
    _load();
  }

  static const _key = 'app_locale';

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final code = prefs.getString(_key);
    if (code != null) state = Locale(code);
  }

  Future<void> setLocale(Locale locale) async {
    state = locale;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, locale.languageCode);
  }
}

enum AuthStatus { unknown, authenticated, unauthenticated }

class AuthState {
  const AuthState({
    this.status = AuthStatus.unknown,
    this.user,
    this.pendingEmail,
    this.devVerificationCode,
  });

  final AuthStatus status;
  final UserModel? user;
  final String? pendingEmail;
  final String? devVerificationCode;

  AuthState copyWith({
    AuthStatus? status,
    UserModel? user,
    String? pendingEmail,
    String? devVerificationCode,
    bool clearPendingEmail = false,
    bool clearDevCode = false,
  }) {
    return AuthState(
      status: status ?? this.status,
      user: user ?? this.user,
      pendingEmail:
          clearPendingEmail ? null : (pendingEmail ?? this.pendingEmail),
      devVerificationCode: clearDevCode
          ? null
          : (devVerificationCode ?? this.devVerificationCode),
    );
  }
}

class AuthNotifier extends StateNotifier<AuthState> {
  AuthNotifier(this._auth, this._api, this._notifications)
      : super(const AuthState()) {
    _init();
  }

  static const _pendingEmailKey = 'pending_verification_email';
  static const _devCodeKey = 'dev_verification_code';

  final AuthService _auth;
  final ApiClient _api;
  final NotificationService _notifications;

  Future<void> _initNotifications() async {
    try {
      await _notifications.init();
    } catch (_) {}
  }

  Future<void> _savePendingEmail(String email, {String? devCode}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_pendingEmailKey, email);
    if (devCode != null) {
      await prefs.setString(_devCodeKey, devCode);
    }
  }

  Future<void> _clearPendingEmailStorage() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_pendingEmailKey);
    await prefs.remove(_devCodeKey);
  }

  Future<(String?, String?)> _loadPendingVerification() async {
    final prefs = await SharedPreferences.getInstance();
    return (
      prefs.getString(_pendingEmailKey),
      prefs.getString(_devCodeKey),
    );
  }

  Future<void> setPendingEmail(String email, {String? devCode}) async {
    if (state.pendingEmail == email &&
        (devCode == null || state.devVerificationCode == devCode)) {
      return;
    }
    await _savePendingEmail(email, devCode: devCode);
    state = AuthState(
      status: AuthStatus.unauthenticated,
      pendingEmail: email,
      devVerificationCode: devCode ?? state.devVerificationCode,
    );
  }

  Future<void> setDevVerificationCode(String code) async {
    final email = state.pendingEmail;
    if (email != null) {
      await _savePendingEmail(email, devCode: code);
    }
    state = state.copyWith(devVerificationCode: code);
  }

  Future<void> clearPendingVerification() async {
    await _clearPendingEmailStorage();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> _init() async {
    final (pendingEmail, devCode) = await _loadPendingVerification();
    if (await _api.hasToken()) {
      try {
        final user = await _auth.fetchProfile();
        state = AuthState(status: AuthStatus.authenticated, user: user);
        await _initNotifications();
        return;
      } catch (_) {
        await _auth.logout();
      }
    }
    state = AuthState(
      status: AuthStatus.unauthenticated,
      pendingEmail: pendingEmail,
      devVerificationCode: devCode,
    );
  }

  Future<void> login(String email, String password) async {
    final user = await _auth.login(email, password);
    state = AuthState(status: AuthStatus.authenticated, user: user);
    await _initNotifications();
  }

  Future<void> register({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String role,
    required String password,
  }) async {
    final result = await _auth.register(
      email: email,
      fullName: fullName,
      phoneNumber: phoneNumber,
      role: role,
      password: password,
    );
    await _savePendingEmail(
      result.email,
      devCode: result.devVerificationCode,
    );
    state = AuthState(
      status: AuthStatus.unauthenticated,
      pendingEmail: result.email,
      devVerificationCode: result.devVerificationCode,
    );
  }

  Future<void> verifyEmail(String email, String code) async {
    final trimmedEmail = email.trim();
    if (trimmedEmail.isEmpty) {
      throw AuthException('Email is required');
    }
    await _auth.verifyEmailCode(trimmedEmail, code);
    await _clearPendingEmailStorage();
    state = state.copyWith(clearPendingEmail: true, clearDevCode: true);
  }

  Future<String?> resendVerificationCode() async {
    final email = state.pendingEmail;
    if (email == null) return null;
    final result = await _auth.resendVerification(email);
    if (result.devVerificationCode != null) {
      await setDevVerificationCode(result.devVerificationCode!);
    } else if (result.emailSent) {
      state = state.copyWith(clearDevCode: true);
    }
    return result.devVerificationCode;
  }

  Future<void> logout() async {
    await _auth.logout();
    state = const AuthState(status: AuthStatus.unauthenticated);
  }

  Future<void> refreshProfile() async {
    final user = await _auth.fetchProfile();
    state = state.copyWith(user: user);
  }
}

final authProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    ref.watch(authServiceProvider),
    ref.watch(apiClientProvider),
    ref.watch(notificationServiceProvider),
  );
});
