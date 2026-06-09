class AdminStats {
  const AdminStats({
    required this.usersTotal,
    required this.workersTotal,
    required this.clientsTotal,
    required this.jobsTotal,
    required this.jobsActive,
    required this.jobsCompleted,
    required this.pendingDisputes,
    required this.pendingVerifications,
    required this.applicationsTotal,
  });

  final int usersTotal;
  final int workersTotal;
  final int clientsTotal;
  final int jobsTotal;
  final int jobsActive;
  final int jobsCompleted;
  final int pendingDisputes;
  final int pendingVerifications;
  final int applicationsTotal;

  factory AdminStats.fromJson(Map<String, dynamic> json) {
    return AdminStats(
      usersTotal: json['users_total'] as int? ?? 0,
      workersTotal: json['workers_total'] as int? ?? 0,
      clientsTotal: json['clients_total'] as int? ?? 0,
      jobsTotal: json['jobs_total'] as int? ?? 0,
      jobsActive: json['jobs_active'] as int? ?? 0,
      jobsCompleted: json['jobs_completed'] as int? ?? 0,
      pendingDisputes: json['pending_disputes'] as int? ?? 0,
      pendingVerifications: json['pending_verifications'] as int? ?? 0,
      applicationsTotal: json['applications_total'] as int? ?? 0,
    );
  }
}
