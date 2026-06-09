import 'package:dio/dio.dart';
import '../models/register_result.dart';
import '../models/user.dart';
import 'api_client.dart';
import 'auth_exception.dart';

class AuthService {
  AuthService(this._api);

  final ApiClient _api;

  Future<RegisterResult> register({
    required String email,
    required String fullName,
    required String phoneNumber,
    required String role,
    required String password,
  }) async {
    try {
      final response = await _api.dio.post('/users/register/', data: {
        'email': email.trim(),
        'full_name': fullName,
        'phone_number': phoneNumber,
        'role': role,
        'password': password,
        'password2': password,
      });
      final data = response.data as Map<String, dynamic>;
      return RegisterResult(
        email: data['email'] as String? ?? email.trim(),
        devVerificationCode: data['dev_verification_code']?.toString(),
        emailConfigured: data['email_configured'] as bool? ?? false,
        emailSent: data['email_sent'] as bool? ?? false,
      );
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }

  Future<UserModel> login(String email, String password) async {
    try {
      final response = await _api.dio.post('/users/login/', data: {
        'email': email.trim(),
        'password': password,
      });
      final data = response.data as Map<String, dynamic>;
      await _api.saveTokens(
        data['access'] as String,
        data['refresh'] as String,
      );
      final userJson = data['user'] as Map<String, dynamic>;
      userJson['is_verified'] = data['user']['is_verified'];
      return UserModel.fromJson(userJson);
    } on DioException catch (e) {
      final data = e.response?.data;
      if (e.response?.statusCode == 403 && data is Map) {
        if (data['needs_verification'] == true) {
          throw AuthException(
            data['error']?.toString() ?? 'Verify your email first',
            needsVerification: true,
            email: data['email'] as String?,
          );
        }
      }
      throw AuthException(_api.extractError(e));
    }
  }

  Future<void> verifyEmailCode(String email, String code) async {
    try {
      await _api.dio.post('/users/verify-email/code/', data: {
        'email': email.trim(),
        'code': code.trim(),
      });
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }

  Future<ResendResult> resendVerification(String email) async {
    try {
      final response = await _api.dio.post('/users/verify-email/resend/', data: {
        'email': email.trim(),
      });
      final data = response.data as Map<String, dynamic>;
      return ResendResult(
        message: data['message'] as String? ?? 'Code sent',
        devVerificationCode: data['dev_verification_code']?.toString(),
        emailSent: data['email_sent'] as bool? ?? false,
      );
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }

  Future<UserModel> fetchProfile() async {
    try {
      final response = await _api.dio.get('/users/profile/');
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }

  Future<UserModel> updateProfile(Map<String, dynamic> data) async {
    try {
      final response = await _api.dio.patch('/users/profile/', data: data);
      return UserModel.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }

  Future<void> logout() => _api.clearTokens();

  Future<String?> requestPasswordReset(String email) async {
    try {
      final response = await _api.dio.post('/users/password-reset/request/', data: {
        'email': email.trim(),
      });
      final data = response.data as Map<String, dynamic>;
      return data['dev_reset_code']?.toString();
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }

  Future<void> confirmPasswordReset({
    required String email,
    required String code,
    required String password,
  }) async {
    try {
      await _api.dio.post('/users/password-reset/confirm/', data: {
        'email': email.trim(),
        'code': code.trim(),
        'password': password,
        'password2': password,
      });
    } on DioException catch (e) {
      throw AuthException(_api.extractError(e));
    }
  }
}
