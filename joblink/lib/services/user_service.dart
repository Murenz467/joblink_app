import 'dart:io';

import 'package:dio/dio.dart';
import '../models/review.dart';
import 'api_client.dart';
class UserService {
  UserService(this._api);

  final ApiClient _api;

  Future<MyReviewsResult> getMyReviews() async {
    try {
      final response = await _api.dio.get('/users/my-reviews/');
      final data = response.data as Map<String, dynamic>;
      List<ReviewModel> parseList(dynamic raw) {
        if (raw is! List) return [];
        return raw
            .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
            .toList();
      }

      return MyReviewsResult(
        given: parseList(data['given']),
        received: parseList(data['received']),
      );
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<List<ReviewModel>> getUserReviews(int userId) async {
    try {
      final response = await _api.dio.get('/users/$userId/reviews/');
      final list = response.data as List;
      return list
          .map((e) => ReviewModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<OtpSendResult> sendPhoneOtp() async {
    try {
      final response = await _api.dio.post('/users/verify/send-otp/');
      final data = response.data as Map<String, dynamic>;
      return OtpSendResult(
        message: data['message'] as String? ?? 'OTP sent',
        devOtp: data['dev_otp']?.toString(),
        smsSent: data['sms_sent'] as bool? ?? false,
        smsConfigured: data['sms_configured'] as bool? ?? false,
      );
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> confirmPhoneOtp(String code) async {
    try {
      await _api.dio.post('/users/verify/confirm-otp/', data: {
        'code': code.trim(),
      });
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<Map<String, dynamic>> getVerificationStatus() async {
    try {
      final response = await _api.dio.get('/users/verify/status/');
      return response.data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> submitIdVerification({
    required File idPhoto,
    required File selfiePhoto,
    String idNumber = '',
  }) async {
    try {
      final form = FormData.fromMap({
        'id_photo': await MultipartFile.fromFile(
          idPhoto.path,
          filename: 'id.jpg',
        ),
        'selfie_photo': await MultipartFile.fromFile(
          selfiePhoto.path,
          filename: 'selfie.jpg',
        ),
        'id_number': idNumber,
      });
      await _api.dio.post('/users/verify/submit/', data: form);
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }
}

class OtpSendResult {
  const OtpSendResult({
    required this.message,
    this.devOtp,
    this.smsSent = false,
    this.smsConfigured = false,
  });

  final String message;
  final String? devOtp;
  final bool smsSent;
  final bool smsConfigured;
}
