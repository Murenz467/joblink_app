import 'dart:io';

import 'package:dio/dio.dart';

import '../models/job.dart';

import '../models/job_category.dart';
import '../models/job_activity.dart';
import '../models/job_report.dart';

import '../models/search_filters.dart';
import '../models/worker_profile.dart';

import 'api_client.dart';



class JobService {

  JobService(this._api);



  final ApiClient _api;



  List<dynamic> _asList(dynamic data) {

    if (data is List) return data;

    if (data is Map<String, dynamic>) {

      if (data['results'] is List) return data['results'] as List;

      if (data.containsKey('id')) return [data];

    }

    return [];

  }



  Future<List<JobCategory>> getCategories() async {

    try {

      final response = await _api.dio.get('/jobs/categories/');

      return _asList(response.data)

          .map((e) => JobCategory.fromJson(e as Map<String, dynamic>))

          .toList();

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<List<WorkerProfile>> getNearbyWorkers({

    required double lat,

    required double lon,

    String? skill,

    String? district,

    double radius = 50,

    WorkerSearchFilters? filters,

  }) async {

    try {

      final response = await _api.dio.get('/jobs/nearby-workers/', queryParameters: {

        'lat': lat,

        'lon': lon,

        if (skill != null) 'skill': skill,

        if (district != null) 'district': district,

        'radius': radius,

        ...?filters?.toQueryParams(),

      });

      return _asList(response.data)

          .map((e) => WorkerProfile.fromJson(e as Map<String, dynamic>))

          .toList();

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<List<Job>> getMyJobs() async {
    try {
      final response = await _api.dio.get('/jobs/mine/');
      return _asList(response.data)
          .map((e) => Job.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      // Older Railway deploys lack /jobs/mine/ — /jobs/ returns client's jobs.
      if (e.response?.statusCode == 404) {
        final fallback = await _api.dio.get('/jobs/');
        return _asList(fallback.data)
            .map((e) => Job.fromJson(e as Map<String, dynamic>))
            .toList();
      }
      throw _api.extractError(e);
    }
  }



  Future<List<Job>> getPostedJobs({JobSearchFilters? filters}) async {

    try {

      final response = await _api.dio.get('/jobs/public/', queryParameters: {

        ...?filters?.toQueryParams(),

      });

      return _asList(response.data)

          .map((e) => Job.fromJson(e as Map<String, dynamic>))

          .toList();

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<Job> createJob(Map<String, dynamic> data) async {

    try {

      final response = await _api.dio.post('/jobs/', data: data);

      return Job.fromJson(response.data as Map<String, dynamic>);

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<Job> getJob(int id) async {

    try {

      final response = await _api.dio.get('/jobs/$id/');

      return Job.fromJson(response.data as Map<String, dynamic>);

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<Job> updateJobStatus(int jobId, String status) async {

    try {

      final response = await _api.dio.patch(

        '/jobs/$jobId/status/',

        data: {'status': status},

      );

      return Job.fromJson(response.data as Map<String, dynamic>);

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<List<JobApplication>> getJobApplications(int jobId) async {

    try {

      final response = await _api.dio.get('/jobs/$jobId/applications/');

      return _asList(response.data)

          .map((e) => JobApplication.fromJson(e as Map<String, dynamic>))

          .toList();

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<JobApplication?> getMyApplicationForJob(int jobId) async {
    try {
      final apps = await getMyApplications();
      for (final app in apps) {
        if (app.job?.id == jobId) return app;
      }
      return null;
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> applyToJob(int jobId, {String? coverNote, double? proposedRate}) async {

    try {

      await _api.dio.post('/jobs/$jobId/apply/', data: {

        if (coverNote != null && coverNote.isNotEmpty) 'cover_note': coverNote,

        if (proposedRate != null) 'proposed_rate': proposedRate,

      });

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<void> acceptApplication(int applicationId) async {

    try {

      await _api.dio.post('/jobs/applications/$applicationId/accept/');

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<void> rejectApplication(int applicationId) async {

    try {

      await _api.dio.post('/jobs/applications/$applicationId/reject/');

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<void> submitReview(

    int jobId, {

    required int revieweeId,

    required int rating,

    String? comment,

  }) async {

    try {

      await _api.dio.post('/jobs/$jobId/review/', data: {

        'reviewee': revieweeId,

        'rating': rating,

        if (comment != null && comment.isNotEmpty) 'comment': comment,

      });

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<List<JobApplication>> getMyApplications() async {

    try {

      final response = await _api.dio.get('/jobs/my-applications/');

      return _asList(response.data)

          .map((e) => JobApplication.fromJson(e as Map<String, dynamic>))

          .toList();

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<WorkerProfile> getWorkerProfile() async {

    try {

      final response = await _api.dio.get('/users/worker/profile/');

      return WorkerProfile.fromJson(response.data as Map<String, dynamic>);

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }



  Future<WorkerProfile> updateWorkerProfile(Map<String, dynamic> data) async {

    try {

      final response = await _api.dio.patch('/users/worker/profile/', data: data);

      return WorkerProfile.fromJson(response.data as Map<String, dynamic>);

    } on DioException catch (e) {

      throw _api.extractError(e);

    }

  }

  Future<List<JobActivity>> getJobTimeline(int jobId) async {
    try {
      final response = await _api.dio.get('/jobs/$jobId/timeline/');
      return _asList(response.data)
          .map((e) => JobActivity.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> submitCompletionProof(
    int jobId, {
    String? completionNote,
    List<String> photoUrls = const [],
  }) async {
    try {
      final note = completionNote?.trim() ?? '';
      if (note.isEmpty && photoUrls.isEmpty) {
        throw 'Add a short note or an optional photo';
      }
      await _api.dio.post('/jobs/$jobId/completion-proof/', data: {
        if (note.isNotEmpty) 'completion_note': note,
        if (photoUrls.isNotEmpty) 'photo_urls': photoUrls,
      });
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<Job> releasePayment(int jobId) async {
    try {
      final response = await _api.dio.post('/jobs/$jobId/release-payment/');
      return Job.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<List<JobReport>> getMyReports() async {
    try {
      final response = await _api.dio.get('/jobs/my-reports/');
      return _asList(response.data)
          .map((e) => JobReport.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

  Future<void> submitReport({
    required int reportedUserId,
    int? jobId,
    required String reason,
    required String description,
    File? evidencePhoto,
  }) async {
    try {
      if (evidencePhoto != null) {
        final form = FormData.fromMap({
          'reported_user': reportedUserId,
          if (jobId != null) 'job': jobId,
          'reason': reason,
          'description': description,
          'photo': await MultipartFile.fromFile(
            evidencePhoto.path,
            filename: 'evidence.jpg',
          ),
        });
        await _api.dio.post('/jobs/report/', data: form);
      } else {
        await _api.dio.post('/jobs/report/', data: {
          'reported_user': reportedUserId,
          if (jobId != null) 'job': jobId,
          'reason': reason,
          'description': description,
        });
      }
    } on DioException catch (e) {
      throw _api.extractError(e);
    }
  }

}


