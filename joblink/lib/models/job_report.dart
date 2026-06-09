class JobReport {
  const JobReport({
    required this.id,
    required this.reason,
    required this.description,
    required this.status,
    required this.createdAt,
    this.jobTitle,
    this.reportedUserName,
    this.reporterName,
    this.evidenceUrls = const [],
  });

  final int id;
  final String reason;
  final String description;
  final String status;
  final DateTime createdAt;
  final String? jobTitle;
  final String? reportedUserName;
  final String? reporterName;
  final List<String> evidenceUrls;

  factory JobReport.fromJson(Map<String, dynamic> json) {
    final reported = json['reported_user'] as Map<String, dynamic>?;
    final reporter = json['reporter'] as Map<String, dynamic>?;
    final jobRaw = json['job'];
    String? jobTitle;
    if (jobRaw is Map<String, dynamic>) {
      jobTitle = jobRaw['title'] as String?;
    }
    return JobReport(
      id: json['id'] as int,
      reason: json['reason'] as String? ?? '',
      description: json['description'] as String? ?? '',
      status: json['status'] as String? ?? 'pending',
      createdAt: DateTime.parse(json['created_at'] as String),
      jobTitle: jobTitle,
      reportedUserName: reported?['full_name'] as String?,
      reporterName: reporter?['full_name'] as String?,
      evidenceUrls: (json['evidence_urls'] as List?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }
}
