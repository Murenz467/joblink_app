import 'user.dart';
import 'worker_profile.dart';

class Job {
  const Job({
    required this.id,
    required this.title,
    required this.description,
    required this.status,
    required this.district,
    this.categoryName,
    this.categoryId,
    this.budget,
    this.paymentMethod = 'cash',
    this.isEmergency = false,
    this.client,
    this.worker,
    this.latitude,
    this.longitude,
    this.sector,
    this.address,
    this.createdAt,
    this.scheduledDate,
    this.workEndDate,
    this.paymentStatus = 'unpaid',
    this.completionProof,
  });

  final int id;
  final String title;
  final String description;
  final String status;
  final String district;
  final String? categoryName;
  final int? categoryId;
  final double? budget;
  final String paymentMethod;
  final bool isEmergency;
  final UserModel? client;
  final WorkerProfile? worker;
  final double? latitude;
  final double? longitude;
  final String? sector;
  final String? address;
  final String? createdAt;
  final String? scheduledDate;
  final String? workEndDate;
  final String paymentStatus;
  final JobCompletionProof? completionProof;

  factory Job.fromJson(Map<String, dynamic> json) {
    return Job(
      id: json['id'] as int,
      title: json['title'] as String,
      description: json['description'] as String,
      status: json['status'] as String,
      district: json['district'] as String? ?? '',
      categoryName: json['category_name'] as String?,
      categoryId: json['category'] as int?,
      budget: _toDouble(json['budget']),
      paymentMethod: json['payment_method'] as String? ?? 'cash',
      isEmergency: json['is_emergency'] as bool? ?? false,
      client: json['client'] != null
          ? UserModel.fromJson(json['client'] as Map<String, dynamic>)
          : null,
      worker: json['worker'] != null
          ? WorkerProfile.fromJson(json['worker'] as Map<String, dynamic>)
          : null,
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      sector: json['sector'] as String?,
      address: json['address'] as String?,
      createdAt: json['created_at'] as String?,
      scheduledDate: json['scheduled_date'] as String?,
      workEndDate: json['work_end_date'] as String?,
      paymentStatus: json['payment_status'] as String? ?? 'unpaid',
      completionProof: json['completion_proof'] != null
          ? JobCompletionProof.fromJson(
              json['completion_proof'] as Map<String, dynamic>,
            )
          : null,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}

class JobCompletionProof {
  const JobCompletionProof({
    required this.completionNote,
    this.photoUrls = const [],
    this.submittedAt,
  });

  final String completionNote;
  final List<String> photoUrls;
  final String? submittedAt;

  factory JobCompletionProof.fromJson(Map<String, dynamic> json) {
    final urls = json['photo_urls'];
    return JobCompletionProof(
      completionNote: json['completion_note'] as String? ?? '',
      photoUrls: urls is List
          ? urls.map((e) => e.toString()).toList()
          : const [],
      submittedAt: json['submitted_at'] as String?,
    );
  }
}

class JobApplication {
  const JobApplication({
    required this.id,
    required this.status,
    this.coverNote,
    this.proposedRate,
    this.worker,
    this.job,
    this.appliedAt,
  });

  final int id;
  final String status;
  final String? coverNote;
  final double? proposedRate;
  final WorkerProfile? worker;
  final Job? job;
  final String? appliedAt;

  factory JobApplication.fromJson(Map<String, dynamic> json) {
    return JobApplication(
      id: json['id'] as int,
      status: json['status'] as String,
      coverNote: json['cover_note'] as String?,
      proposedRate: _toDouble(json['proposed_rate']),
      worker: json['worker'] != null
          ? WorkerProfile.fromJson(json['worker'] as Map<String, dynamic>)
          : null,
      job: json['job'] != null
          ? Job.fromJson(json['job'] as Map<String, dynamic>)
          : null,
      appliedAt: json['applied_at'] as String?,
    );
  }

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
