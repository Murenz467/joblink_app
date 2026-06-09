class JobSearchFilters {
  const JobSearchFilters({
    this.category,
    this.district,
    this.minBudget,
    this.maxBudget,
    this.emergencyOnly = false,
    this.scheduledAfter,
    this.scheduledBefore,
  });

  final String? category;
  final String? district;
  final double? minBudget;
  final double? maxBudget;
  final bool emergencyOnly;
  final String? scheduledAfter;
  final String? scheduledBefore;

  bool get hasActiveFilters =>
      (category != null && category!.isNotEmpty) ||
      (district != null && district!.isNotEmpty) ||
      minBudget != null ||
      maxBudget != null ||
      emergencyOnly ||
      (scheduledAfter != null && scheduledAfter!.isNotEmpty);

  JobSearchFilters copyWith({
    String? category,
    String? district,
    double? minBudget,
    double? maxBudget,
    bool? emergencyOnly,
    String? scheduledAfter,
    String? scheduledBefore,
    bool clearCategory = false,
    bool clearDistrict = false,
    bool clearMinBudget = false,
    bool clearMaxBudget = false,
    bool clearScheduledAfter = false,
  }) {
    return JobSearchFilters(
      category: clearCategory ? null : (category ?? this.category),
      district: clearDistrict ? null : (district ?? this.district),
      minBudget: clearMinBudget ? null : (minBudget ?? this.minBudget),
      maxBudget: clearMaxBudget ? null : (maxBudget ?? this.maxBudget),
      emergencyOnly: emergencyOnly ?? this.emergencyOnly,
      scheduledAfter: clearScheduledAfter
          ? null
          : (scheduledAfter ?? this.scheduledAfter),
      scheduledBefore: scheduledBefore ?? this.scheduledBefore,
    );
  }

  Map<String, dynamic> toQueryParams() {
    return {
      if (category != null && category!.isNotEmpty) 'category': category,
      if (district != null && district!.isNotEmpty) 'district': district,
      if (minBudget != null) 'min_budget': minBudget!.round(),
      if (maxBudget != null) 'max_budget': maxBudget!.round(),
      if (emergencyOnly) 'emergency': 'true',
      if (scheduledAfter != null && scheduledAfter!.isNotEmpty)
        'scheduled_after': scheduledAfter,
      if (scheduledBefore != null && scheduledBefore!.isNotEmpty)
        'scheduled_before': scheduledBefore,
    };
  }
}

class WorkerSearchFilters {
  const WorkerSearchFilters({
    this.minRating,
    this.verifiedOnly = false,
    this.district,
  });

  final double? minRating;
  final bool verifiedOnly;
  final String? district;

  bool get hasActiveFilters =>
      minRating != null || verifiedOnly || (district != null && district!.isNotEmpty);

  Map<String, dynamic> toQueryParams() {
    return {
      if (minRating != null) 'min_rating': minRating,
      if (verifiedOnly) 'verified_only': 'true',
      if (district != null && district!.isNotEmpty) 'district': district,
    };
  }
}
