import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/search_filters.dart';
import '../../models/worker_profile.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';
import '../widgets/job_filters_sheet.dart';

class NearbyWorkersScreen extends ConsumerStatefulWidget {
  const NearbyWorkersScreen({super.key, required this.skill});

  final String skill;

  @override
  ConsumerState<NearbyWorkersScreen> createState() =>
      _NearbyWorkersScreenState();
}

class _NearbyWorkersScreenState extends ConsumerState<NearbyWorkersScreen> {
  List<WorkerProfile>? _workers;
  String? _error;
  bool _loading = true;
  WorkerSearchFilters _filters = const WorkerSearchFilters();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final user = ref.read(authProvider).user;
      final location = await ref.read(locationServiceProvider).resolveLocation(
            user: user,
          );
      final workers = await ref.read(jobServiceProvider).getNearbyWorkers(
            lat: location.lat,
            lon: location.lon,
            skill: widget.skill,
            district: _filters.district ?? location.district,
            filters: _filters,
          );
      setState(() {
        _workers = workers;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppPageHeader(
        title: widget.skill,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: Badge(
              isLabelVisible: _filters.hasActiveFilters,
              child: const Icon(Icons.tune_rounded),
            ),
            onPressed: () async {
              final result = await showWorkerFiltersSheet(
                context,
                initial: _filters,
              );
              if (result == null) return;
              setState(() => _filters = result);
              await _load();
            },
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppRadius.md),
                border: Border.all(color: AppColors.primary.withValues(alpha: 0.15)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.near_me_rounded, color: AppColors.primary),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: Text(
                      l10n.nearbyWorkers,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ),
                  if (_workers != null)
                    StatusChip(
                      label: '${_workers!.length}',
                      color: AppColors.primary,
                    ),
                ],
              ),
            ),
          ),
          Expanded(
            child: _loading
                ? const LoadingView()
                : _error != null
                    ? ErrorView(message: _error!, onRetry: _load)
                    : _workers!.isEmpty
                        ? EmptyState(
                            icon: Icons.person_search_rounded,
                            message: l10n.noWorkersFound,
                          )
                        : RefreshIndicator(
                            color: AppColors.primary,
                            onRefresh: _load,
                            child: ListView.builder(
                              padding: const EdgeInsets.all(AppSpacing.lg),
                              itemCount: _workers!.length,
                              itemBuilder: (context, index) {
                                final w = _workers![index];
                                return WorkerCard(
                                  name: w.user.fullName,
                                  photoUrl: w.user.profilePhoto,
                                  skill: w.skillCategory,
                                  rating: w.averageRating,
                                  reviewCount: w.totalReviews,
                                  dailyRate: w.dailyRate,
                                  distanceKm: w.distanceKm,
                                  isAvailable: w.isAvailable,
                                  isVerified: w.isVerified,
                                  onTap: () => context.push(
                                    '/client/worker/${w.id}',
                                    extra: w,
                                  ),
                                );
                              },
                            ),
                          ),
          ),
        ],
      ),
    );
  }
}
