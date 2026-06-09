class WorkerPortfolioItem {
  const WorkerPortfolioItem({
    required this.id,
    required this.imageUrl,
    this.description = '',
    this.uploadedAt,
  });

  final int id;
  final String imageUrl;
  final String description;
  final DateTime? uploadedAt;

  factory WorkerPortfolioItem.fromJson(Map<String, dynamic> json) {
    return WorkerPortfolioItem(
      id: json['id'] as int,
      imageUrl: json['image'] as String? ?? '',
      description: json['description'] as String? ?? '',
      uploadedAt: json['uploaded_at'] != null
          ? DateTime.tryParse(json['uploaded_at'] as String)
          : null,
    );
  }
}
