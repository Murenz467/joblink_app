import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/review.dart';
import 'app_components.dart';
import 'user_avatar.dart';

class ReviewListWidget extends StatelessWidget {
  const ReviewListWidget({
    super.key,
    required this.reviews,
    this.emptyMessage,
  });

  final List<ReviewModel> reviews;
  final String? emptyMessage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (reviews.isEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: AppSpacing.md),
        child: Text(
          emptyMessage ?? l10n.noReviewsYet,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      );
    }

    return Column(
      children: reviews
          .map((r) => _ReviewTile(review: r))
          .toList(),
    );
  }
}

class _ReviewTile extends StatelessWidget {
  const _ReviewTile({required this.review});

  final ReviewModel review;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          UserAvatar(
            name: review.reviewer.fullName,
            photoUrl: review.reviewer.profilePhoto,
            radius: 20,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        review.reviewer.fullName,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      '${review.rating} ★',
                      style: const TextStyle(
                        color: AppColors.star,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ],
                ),
                if (review.jobTitle != null && review.jobTitle!.isNotEmpty)
                  Text(
                    review.jobTitle!,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                if (review.comment.isNotEmpty) ...[
                  const SizedBox(height: AppSpacing.xs),
                  Text(review.comment),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class RatingSummaryChip extends StatelessWidget {
  const RatingSummaryChip({
    super.key,
    required this.rating,
    required this.reviewCount,
    this.label,
  });

  final double rating;
  final int reviewCount;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final text = label != null
        ? '$label: ${rating.toStringAsFixed(1)} ★ ($reviewCount)'
        : '${rating.toStringAsFixed(1)} ★ ($reviewCount)';
    return StatusChip(
      label: text,
      color: AppColors.star,
      background: AppColors.star.withValues(alpha: 0.12),
    );
  }
}
