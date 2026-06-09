class JobActivity {
  const JobActivity({
    required this.id,
    required this.eventType,
    required this.message,
    required this.actorName,
    required this.createdAt,
  });

  final int id;
  final String eventType;
  final String message;
  final String actorName;
  final DateTime createdAt;

  factory JobActivity.fromJson(Map<String, dynamic> json) {
    return JobActivity(
      id: json['id'] as int,
      eventType: json['event_type'] as String? ?? '',
      message: json['message'] as String? ?? '',
      actorName: json['actor_name'] as String? ?? 'System',
      createdAt: DateTime.parse(json['created_at'] as String),
    );
  }
}
