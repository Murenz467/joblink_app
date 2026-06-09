class JobCategory {
  const JobCategory({
    required this.id,
    required this.name,
    this.icon = '',
  });

  final int id;
  final String name;
  final String icon;

  factory JobCategory.fromJson(Map<String, dynamic> json) {
    return JobCategory(
      id: json['id'] as int,
      name: json['name'] as String,
      icon: json['icon'] as String? ?? '',
    );
  }
}
