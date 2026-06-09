import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/worker_profile.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/portfolio_gallery.dart';
import '../widgets/review_list_widget.dart';
import '../widgets/user_avatar.dart';

class WorkerDetailScreen extends ConsumerWidget {
  const WorkerDetailScreen({super.key, required this.worker});

  final WorkerProfile worker;

  Future<void> _startChat(BuildContext context, WidgetRef ref) async {
    try {
      final convo = await ref
          .read(chatServiceProvider)
          .startConversation(worker.user.id);
      if (context.mounted) {
        context.push(
          '/client/chat/${convo.id}',
          extra: worker.user,
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 220,
            pinned: true,
            stretch: true,
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: AppColors.headerGradient,
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),
                    UserAvatar(
                      name: worker.user.fullName,
                      photoUrl: worker.user.profilePhoto,
                      radius: 44,
                      fontSize: 36,
                    ),
                  ],
                ),
              ),
            ),
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          worker.user.fullName,
                          style: Theme.of(context).textTheme.headlineMedium,
                        ),
                      ),
                      if (worker.isVerified)
                        const Icon(Icons.verified_rounded, color: AppColors.primary),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    worker.skillCategory,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      StatusChip(
                        label: '${worker.averageRating.toStringAsFixed(1)} ★ (${worker.totalReviews})',
                        color: AppColors.star,
                        background: AppColors.star.withValues(alpha: 0.12),
                      ),
                      if (worker.distanceKm != null)
                        StatusChip(
                          label: '${worker.distanceKm!.toStringAsFixed(1)} ${l10n.kmAway}',
                          color: AppColors.accent,
                        ),
                      StatusChip(
                        label: worker.isAvailable ? l10n.available : l10n.unavailable,
                        color: worker.isAvailable ? AppColors.primary : AppColors.textSecondary,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _InfoCard(
                    children: [
                      _InfoRow(label: l10n.dailyRate, value: worker.dailyRate != null
                          ? '${worker.dailyRate!.toStringAsFixed(0)} RWF${l10n.perDay}'
                          : '—'),
                      _InfoRow(label: l10n.district, value: worker.user.district ?? '—'),
                      _InfoRow(label: l10n.jobsDone, value: '${worker.totalJobsDone}'),
                    ],
                  ),
                  if (worker.bio.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.bio, style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.surfaceMuted,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: AppColors.border),
                      ),
                      child: Text(worker.bio),
                    ),
                  ],
                  if (worker.portfolio.isNotEmpty) ...[
                    const SizedBox(height: AppSpacing.lg),
                    Text(l10n.portfolio,
                        style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: AppSpacing.sm),
                    PortfolioGallery(items: worker.portfolio),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  Text(l10n.recentReviews,
                      style: Theme.of(context).textTheme.titleMedium),
                  const SizedBox(height: AppSpacing.sm),
                  _WorkerReviewsSection(userId: worker.user.id),
                  const SizedBox(height: AppSpacing.xl),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(AppSpacing.md),
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      border: Border.all(
                        color: AppColors.primary.withValues(alpha: 0.2),
                      ),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.info_outline_rounded,
                          color: AppColors.primary,
                          size: 20,
                        ),
                        const SizedBox(width: AppSpacing.sm),
                        Expanded(
                          child: Text(
                            l10n.hireViaJobHint,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: l10n.contact,
                    onPressed: () => _startChat(context, ref),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WorkerReviewsSection extends ConsumerStatefulWidget {
  const _WorkerReviewsSection({required this.userId});

  final int userId;

  @override
  ConsumerState<_WorkerReviewsSection> createState() =>
      _WorkerReviewsSectionState();
}

class _WorkerReviewsSectionState extends ConsumerState<_WorkerReviewsSection> {
  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return FutureBuilder(
      future: ref.read(userServiceProvider).getUserReviews(widget.userId),
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Padding(
            padding: EdgeInsets.all(AppSpacing.md),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }
        if (snapshot.hasError) {
          return Text(snapshot.error.toString());
        }
        return ReviewListWidget(
          reviews: snapshot.data ?? [],
          emptyMessage: l10n.noReviewsYet,
        );
      },
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(children: children),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.sm),
      child: Row(
        children: [
          Expanded(
            child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
          ),
          Text(
            value,
            style: const TextStyle(fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
