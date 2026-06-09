import 'user.dart';
import 'worker_portfolio_item.dart';

class WorkerProfile {
  const WorkerProfile({
    required this.id,
    required this.user,
    required this.skillCategory,
    this.bio = '',
    this.dailyRate,
    this.hourlyRate,
    this.verificationStatus = 'pending',
    this.isAvailable = true,
    this.averageRating = 0,
    this.totalReviews = 0,
    this.totalJobsDone = 0,
    this.distanceKm,
    this.portfolio = const [],
  });

  final int id;
  final UserModel user;
  final String skillCategory;
  final String bio;
  final double? dailyRate;
  final double? hourlyRate;
  final String verificationStatus;
  final bool isAvailable;
  final double averageRating;
  final int totalReviews;
  final int totalJobsDone;
  final double? distanceKm;
  final List<WorkerPortfolioItem> portfolio;

  bool get isVerified => verificationStatus == 'verified';

  factory WorkerProfile.fromJson(Map<String, dynamic> json) {
    return WorkerProfile(
      id: json['id'] as int,
      user: UserModel.fromJson(json['user'] as Map<String, dynamic>),
      skillCategory: json['skill_category'] as String? ?? '',
      bio: json['bio'] as String? ?? '',
      dailyRate: _toDouble(json['daily_rate']),
      hourlyRate: _toDouble(json['hourly_rate']),
      verificationStatus: json['verification_status'] as String? ?? 'pending',
      isAvailable: json['is_available'] as bool? ?? true,
      averageRating: _toDouble(json['average_rating']) ?? 0,
      totalReviews: json['total_reviews'] as int? ?? 0,
      totalJobsDone: json['total_jobs_done'] as int? ?? 0,
      distanceKm: _toDouble(json['distance_km']),
      portfolio: (json['portfolio'] as List<dynamic>?)
              ?.map((e) =>
                  WorkerPortfolioItem.fromJson(e as Map<String, dynamic>))
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toUpdateJson() => {
        'skill_category': skillCategory,
        'bio': bio,
        'daily_rate': dailyRate,
        'is_available': isAvailable,
      };

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
