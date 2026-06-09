import 'package:dio/dio.dart';
import '../models/admin_stats.dart';
import '../models/job_report.dart';
import '../models/user.dart';
import '../models/verification_request.dart';
import 'api_client.dart';

class AdminService {
  AdminService(this._api);

  final ApiClient _api;

  List<dynamic> _asList(dynamic data) {
    if (data is List) return data;
    if (data is Map<String, dynamic> && data['results'] is List) {
      return data['results'] as List;
    }
    return [];
  }

  Future<AdminStats> getStats() async {
    try {
      final response = await _api.dio.get('/admin/stats/');
      return AdminStats.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<List<JobReport>> getReports({String status = 'pending'}) async {
    try {
      final response = await _api.dio.get(
        '/admin/reports/',
        queryParameters: {'status': status},
      );
      return _asList(response.data)
          .map((e) => JobReport.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> resolveReport(
    int reportId, {
    required String action,
    String? note,
    String paymentAction = 'none',
  }) async {
    try {
      await _api.dio.post('/admin/reports/$reportId/resolve/', data: {
        'action': action,
        if (note != null && note.isNotEmpty) 'note': note,
        'payment_action': paymentAction,
      });
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<List<VerificationRequestModel>> getPendingVerifications() async {
    try {
      final response = await _api.dio.get('/users/admin/verifications/');
      return _asList(response.data)
          .map((e) => VerificationRequestModel.fromJson(
                e as Map<String, dynamic>,
              ))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> reviewVerification(
    int id, {
    required String action,
    String? note,
  }) async {
    try {
      await _api.dio.post(
        '/users/admin/verifications/$id/review/',
        data: {
          'action': action,
          if (note != null && note.isNotEmpty) 'note': note,
        },
      );
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<List<UserModel>> getUsers({String? search, String? role}) async {
    try {
      final response = await _api.dio.get(
        '/admin/users/',
        queryParameters: {
          if (search != null && search.isNotEmpty) 'search': search,
          if (role != null && role.isNotEmpty) 'role': role,
        },
      );
      return _asList(response.data)
          .map((e) => UserModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> manageUser(int userId, String action) async {
    try {
      await _api.dio.post('/admin/users/$userId/manage/', data: {
        'action': action,
      });
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }
}
