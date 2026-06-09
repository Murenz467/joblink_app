import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job.dart';
import '../../models/job_category.dart';
import '../../models/search_filters.dart';
import '../../providers/app_providers.dart';
import '../shared/notification_bell.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/job_filters_sheet.dart';

class WorkerExploreScreen extends ConsumerStatefulWidget {
  const WorkerExploreScreen({super.key});

  @override
  ConsumerState<WorkerExploreScreen> createState() =>
      _WorkerExploreScreenState();
}

class _WorkerExploreScreenState extends ConsumerState<WorkerExploreScreen> {
  final _searchController = TextEditingController();
  List<Job>? _jobs;
  List<JobCategory>? _categories;
  String? _error;
  bool _loading = true;
  String _query = '';
  String? _chipCategory;
  JobSearchFilters _filters = const JobSearchFilters();

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() => _query = _searchController.text.trim().toLowerCase());
    });
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final jobs = await ref
          .read(jobServiceProvider)
          .getPostedJobs(filters: _filters);
      final categories = await ref.read(jobServiceProvider).getCategories();
      setState(() {
        _jobs = jobs;
        _categories = categories;
        _loading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loading = false;
      });
    }
  }

  Future<void> _openFilters() async {
    final result = await showJobFiltersSheet(
      context,
      initial: _filters,
      categories: _categories?.map((c) => c.name).toList() ?? [],
    );
    if (result == null) return;
    setState(() {
      _filters = result;
      _chipCategory = result.category;
    });
    await _load();
  }

  void _selectChipCategory(String? name) {
    setState(() {
      _chipCategory = name;
      _filters = JobSearchFilters(
        category: name,
        district: _filters.district,
        minBudget: _filters.minBudget,
        maxBudget: _filters.maxBudget,
        emergencyOnly: _filters.emergencyOnly,
      );
    });
    _load();
  }

  List<Job> get _filtered {
    if (_jobs == null) return [];
    if (_query.isEmpty) return _jobs!;
    return _jobs!.where((job) {
      final haystack =
          '${job.title} ${job.categoryName ?? ''} ${job.district}'.toLowerCase();
      return haystack.contains(_query);
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageHeader(
        title: l10n.browseJobs,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [NotificationBellButton()],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _load,
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.md,
                            AppSpacing.lg,
                            AppSpacing.sm,
                          ),
                          child: ExploreSearchBar(
                            controller: _searchController,
                            hint: l10n.searchJobs,
                            onFilterTap: _openFilters,
                            showFilterBadge: _filters.hasActiveFilters,
                          ),
                        ),
                      ),
                      if (_categories != null && _categories!.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: CategoryFilterChips(
                              categories: _categories!,
                              selected: _chipCategory ?? _filters.category,
                              allLabel: l10n.all,
                              onSelected: _selectChipCategory,
                            ),
                          ),
                        ),
                      if (_filters.hasActiveFilters &&
                          (_filters.district != null || _filters.emergencyOnly))
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.lg,
                            ),
                            child: Wrap(
                              spacing: AppSpacing.sm,
                              children: [
                                if (_filters.district != null)
                                  Chip(
                                    label: Text(_filters.district!),
                                    onDeleted: () {
                                      setState(() => _filters =
                                          _filters.copyWith(clearDistrict: true));
                                      _load();
                                    },
                                  ),
                                if (_filters.emergencyOnly)
                                  Chip(
                                    label: Text(l10n.emergencyOnly),
                                    onDeleted: () {
                                      setState(() => _filters = JobSearchFilters(
                                            category: _filters.category,
                                            district: _filters.district,
                                            minBudget: _filters.minBudget,
                                            maxBudget: _filters.maxBudget,
                                          ));
                                      _load();
                                    },
                                  ),
                              ],
                            ),
                          ),
                        ),
                      SliverToBoxAdapter(
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            AppSpacing.sm,
                            AppSpacing.lg,
                            AppSpacing.xs,
                          ),
                          child: Text(
                            filtered.isEmpty
                                ? l10n.noResults
                                : '${filtered.length} ${l10n.openJobs.toLowerCase()}',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ),
                      ),
                      if (filtered.isEmpty)
                        SliverFillRemaining(
                          hasScrollBody: false,
                          child: EmptyState(
                            icon: Icons.search_off_rounded,
                            message: l10n.noResults,
                          ),
                        )
                      else
                        SliverPadding(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.lg,
                            0,
                            AppSpacing.lg,
                            AppSpacing.lg,
                          ),
                          sliver: SliverList.separated(
                            itemCount: filtered.length,
                            separatorBuilder: (_, __) =>
                                const SizedBox(height: AppSpacing.sm),
                            itemBuilder: (context, index) {
                              final job = filtered[index];
                              return CompactJobTile(
                                job: job,
                                onTap: () => context.push(
                                  '/worker/job/${job.id}',
                                  extra: job,
                                ),
                              );
                            },
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
