import 'user.dart';

class ReviewModel {
  const ReviewModel({
    required this.id,
    required this.rating,
    required this.reviewer,
    this.comment = '',
    this.jobTitle,
    this.createdAt,
  });

  final int id;
  final int rating;
  final UserModel reviewer;
  final String comment;
  final String? jobTitle;
  final DateTime? createdAt;

  factory ReviewModel.fromJson(Map<String, dynamic> json) {
    final job = json['job'];
    String? title;
    if (job is Map<String, dynamic>) {
      title = job['title'] as String?;
    }
    return ReviewModel(
      id: json['id'] as int,
      rating: json['rating'] as int? ?? 0,
      reviewer: UserModel.fromJson(
        json['reviewer'] as Map<String, dynamic>,
      ),
      comment: json['comment'] as String? ?? '',
      jobTitle: title,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'] as String)
          : null,
    );
  }
}

class MyReviewsResult {
  const MyReviewsResult({
    required this.given,
    required this.received,
  });

  final List<ReviewModel> given;
  final List<ReviewModel> received;
}
