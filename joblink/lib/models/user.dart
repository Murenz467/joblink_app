class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.phoneNumber,
    required this.role,
    this.profilePhoto,
    this.district,
    this.sector,
    this.latitude,
    this.longitude,
    this.isVerified = false,
    this.isStaff = false,
    this.isActive = true,
    this.employerAverageRating = 0,
    this.employerTotalReviews = 0,
  });

  final int id;
  final String email;
  final String fullName;
  final String phoneNumber;
  final String role;
  final String? profilePhoto;
  final String? district;
  final String? sector;
  final double? latitude;
  final double? longitude;
  final bool isVerified;
  final bool isStaff;
  final bool isActive;
  final double employerAverageRating;
  final int employerTotalReviews;

  bool get isClient => role == 'client';
  bool get isWorker => role == 'worker';
  bool get hasProfilePhoto =>
      profilePhoto != null && profilePhoto!.trim().isNotEmpty;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] as int,
      email: json['email'] as String,
      fullName: json['full_name'] as String,
      phoneNumber: json['phone_number'] as String,
      role: json['role'] as String,
      profilePhoto: json['profile_photo'] as String?,
      district: json['district'] as String?,
      sector: json['sector'] as String?,
      latitude: _toDouble(json['latitude']),
      longitude: _toDouble(json['longitude']),
      isVerified: json['is_verified'] as bool? ?? false,
      isStaff: json['is_staff'] as bool? ?? false,
      isActive: json['is_active'] as bool? ?? true,
      employerAverageRating:
          _toDouble(json['employer_average_rating']) ?? 0,
      employerTotalReviews:
          json['employer_total_reviews'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'full_name': fullName,
        'phone_number': phoneNumber,
        'district': district,
        'sector': sector,
        'latitude': latitude,
        'longitude': longitude,
      };

  static double? _toDouble(dynamic value) {
    if (value == null) return null;
    if (value is num) return value.toDouble();
    return double.tryParse(value.toString());
  }
}
