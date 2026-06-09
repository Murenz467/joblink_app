import 'package:dio/dio.dart';
import 'package:mime/mime.dart';
import '../models/worker_portfolio_item.dart';
import 'api_client.dart';

class UploadService {
  UploadService(this._api);

  final ApiClient _api;

  Future<String> uploadProfilePhoto({
    required List<int> bytes,
    required String filename,
  }) async {
    try {
      final response = await _api.dio.post(
        '/users/profile/photo/',
        data: FormData.fromMap({
          'photo': MultipartFile.fromBytes(
            bytes,
            filename: filename,
            contentType: DioMediaType.parse(
              lookupMimeType(filename) ?? 'image/jpeg',
            ),
          ),
        }),
      );
      final data = response.data as Map<String, dynamic>;
      return data['photo_url'] as String? ??
          data['profile_photo'] as String? ??
          '';
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<WorkerPortfolioItem> uploadPortfolioPhoto({
    required List<int> bytes,
    required String filename,
    String description = '',
  }) async {
    try {
      final response = await _api.dio.post(
        '/users/worker/portfolio/upload/',
        data: FormData.fromMap({
          'image': MultipartFile.fromBytes(
            bytes,
            filename: filename,
            contentType: DioMediaType.parse(
              lookupMimeType(filename) ?? 'image/jpeg',
            ),
          ),
          if (description.isNotEmpty) 'description': description,
        }),
      );
      return WorkerPortfolioItem.fromJson(
        response.data as Map<String, dynamic>,
      );
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> deletePortfolioPhoto(int id) async {
    try {
      await _api.dio.delete('/users/worker/portfolio/$id/delete/');
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> uploadCompletionProofPhoto({
    required int jobId,
    required List<int> bytes,
    required String filename,
    String? completionNote,
  }) async {
    try {
      await _api.dio.post(
        '/jobs/$jobId/completion-proof/',
        data: FormData.fromMap({
          if (completionNote != null && completionNote.isNotEmpty)
            'completion_note': completionNote,
          'photo': MultipartFile.fromBytes(
            bytes,
            filename: filename,
            contentType: DioMediaType.parse(
              lookupMimeType(filename) ?? 'image/jpeg',
            ),
          ),
        }),
      );
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }
}
