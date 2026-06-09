class VerificationRequestModel {
  const VerificationRequestModel({
    required this.id,
    required this.status,
    required this.workerName,
    required this.workerPhone,
    required this.workerDistrict,
    required this.idPhoto,
    required this.selfiePhoto,
    this.idNumber,
    this.submittedAt,
    this.adminNote,
  });

  final int id;
  final String status;
  final String workerName;
  final String workerPhone;
  final String workerDistrict;
  final String idPhoto;
  final String selfiePhoto;
  final String? idNumber;
  final String? submittedAt;
  final String? adminNote;

  factory VerificationRequestModel.fromJson(Map<String, dynamic> json) {
    return VerificationRequestModel(
      id: json['id'] as int,
      status: json['status'] as String? ?? 'pending',
      workerName: json['worker_name'] as String? ?? '',
      workerPhone: json['worker_phone'] as String? ?? '',
      workerDistrict: json['worker_district'] as String? ?? '',
      idPhoto: json['id_photo'] as String? ?? '',
      selfiePhoto: json['selfie_photo'] as String? ?? '',
      idNumber: json['id_number'] as String?,
      submittedAt: json['submitted_at'] as String?,
      adminNote: json['admin_note'] as String?,
    );
  }
}
