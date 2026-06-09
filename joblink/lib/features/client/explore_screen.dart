import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_category.dart';
import '../../providers/app_providers.dart';
import '../shared/notification_bell.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';
import '../widgets/dashboard_widgets.dart';

class ClientExploreScreen extends ConsumerStatefulWidget {
  const ClientExploreScreen({super.key});

  @override
  ConsumerState<ClientExploreScreen> createState() =>
      _ClientExploreScreenState();
}

class _ClientExploreScreenState extends ConsumerState<ClientExploreScreen> {
  final _searchController = TextEditingController();
  List<JobCategory>? _categories;
  String? _error;
  bool _loading = true;
  String _query = '';
  String? _selectedCategory;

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
      final categories = await ref.read(jobServiceProvider).getCategories();
      setState(() {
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

  List<JobCategory> get _filtered {
    if (_categories == null) return [];
    var list = _categories!;
    if (_selectedCategory != null) {
      list = list.where((c) => c.name == _selectedCategory).toList();
    }
    if (_query.isEmpty) return list;
    return list
        .where((c) => c.name.toLowerCase().contains(_query))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final filtered = _filtered;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppPageHeader(
        title: l10n.allServices,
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
                            hint: l10n.searchServices,
                          ),
                        ),
                      ),
                      if (_categories != null && _categories!.isNotEmpty)
                        SliverToBoxAdapter(
                          child: Padding(
                            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                            child: CategoryFilterChips(
                              categories: _categories!,
                              selected: _selectedCategory,
                              allLabel: l10n.all,
                              onSelected: (name) {
                                setState(() => _selectedCategory = name);
                              },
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
                                : '${filtered.length} ${l10n.categories.toLowerCase()}',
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
                          sliver: SliverGrid(
                            gridDelegate:
                                const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 3,
                              mainAxisSpacing: AppSpacing.sm,
                              crossAxisSpacing: AppSpacing.sm,
                              childAspectRatio: 0.88,
                            ),
                            delegate: SliverChildBuilderDelegate(
                              (context, index) {
                                final cat = filtered[index];
                                return ExploreCategoryTile(
                                  category: cat,
                                  onTap: () => context.push(
                                    '/client/workers?skill=${Uri.encodeComponent(cat.name)}',
                                  ),
                                );
                              },
                              childCount: filtered.length,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
    );
  }
}
