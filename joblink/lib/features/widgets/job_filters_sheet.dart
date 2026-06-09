import 'package:flutter/material.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/search_filters.dart';
import 'app_components.dart';

Future<JobSearchFilters?> showJobFiltersSheet(
  BuildContext context, {
  required JobSearchFilters initial,
  List<String> categories = const [],
}) {
  return showModalBottomSheet<JobSearchFilters>(
    context: context,
    isScrollControlled: true,
    builder: (ctx) => _JobFiltersSheet(
      initial: initial,
      categories: categories,
    ),
  );
}

class _JobFiltersSheet extends StatefulWidget {
  const _JobFiltersSheet({
    required this.initial,
    required this.categories,
  });

  final JobSearchFilters initial;
  final List<String> categories;

  @override
  State<_JobFiltersSheet> createState() => _JobFiltersSheetState();
}

class _JobFiltersSheetState extends State<_JobFiltersSheet> {
  late String? _category = widget.initial.category;
  late final _district = TextEditingController(text: widget.initial.district ?? '');
  late final _minBudget = TextEditingController(
    text: widget.initial.minBudget?.toStringAsFixed(0) ?? '',
  );
  late final _maxBudget = TextEditingController(
    text: widget.initial.maxBudget?.toStringAsFixed(0) ?? '',
  );
  late bool _emergency = widget.initial.emergencyOnly;

  @override
  void dispose() {
    _district.dispose();
    _minBudget.dispose();
    _maxBudget.dispose();
    super.dispose();
  }

  JobSearchFilters _buildFilters() {
    return JobSearchFilters(
      category: _category,
      district: _district.text.trim().isEmpty ? null : _district.text.trim(),
      minBudget: double.tryParse(_minBudget.text.trim()),
      maxBudget: double.tryParse(_maxBudget.text.trim()),
      emergencyOnly: _emergency,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: AppSpacing.lg,
        right: AppSpacing.lg,
        top: AppSpacing.lg,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppSpacing.lg,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.filters, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          if (widget.categories.isNotEmpty)
            DropdownButtonFormField<String>(
              value: _category,
              decoration: InputDecoration(labelText: l10n.category),
              items: [
                DropdownMenuItem(value: null, child: Text(l10n.allCategories)),
                ...widget.categories.map(
                  (c) => DropdownMenuItem(value: c, child: Text(c)),
                ),
              ],
              onChanged: (v) => setState(() => _category = v),
            ),
          const SizedBox(height: AppSpacing.sm),
          AppTextField(
            controller: _district,
            label: l10n.district,
            icon: Icons.place_outlined,
          ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppTextField(
                  controller: _minBudget,
                  label: l10n.minBudget,
                  icon: Icons.payments_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: AppTextField(
                  controller: _maxBudget,
                  label: l10n.maxBudget,
                  icon: Icons.payments_outlined,
                  keyboardType: TextInputType.number,
                ),
              ),
            ],
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.emergencyOnly),
            value: _emergency,
            activeThumbColor: AppColors.primary,
            onChanged: (v) => setState(() => _emergency = v),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context, const JobSearchFilters()),
                  child: Text(l10n.clearFilters),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(context, _buildFilters()),
                  child: Text(l10n.applyFilters),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

Future<WorkerSearchFilters?> showWorkerFiltersSheet(
  BuildContext context, {
  required WorkerSearchFilters initial,
}) {
  return showModalBottomSheet<WorkerSearchFilters>(
    context: context,
    builder: (ctx) => _WorkerFiltersSheet(initial: initial),
  );
}

class _WorkerFiltersSheet extends StatefulWidget {
  const _WorkerFiltersSheet({required this.initial});

  final WorkerSearchFilters initial;

  @override
  State<_WorkerFiltersSheet> createState() => _WorkerFiltersSheetState();
}

class _WorkerFiltersSheetState extends State<_WorkerFiltersSheet> {
  late double _minRating = widget.initial.minRating ?? 0;
  late bool _verifiedOnly = widget.initial.verifiedOnly;
  late final _district =
      TextEditingController(text: widget.initial.district ?? '');

  @override
  void dispose() {
    _district.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.filters, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: AppSpacing.md),
          Text('${l10n.minRating}: ${_minRating.toStringAsFixed(1)} ★'),
          Slider(
            value: _minRating,
            min: 0,
            max: 5,
            divisions: 10,
            label: _minRating.toStringAsFixed(1),
            onChanged: (v) => setState(() => _minRating = v),
          ),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(l10n.verifiedOnly),
            value: _verifiedOnly,
            activeThumbColor: AppColors.primary,
            onChanged: (v) => setState(() => _verifiedOnly = v),
          ),
          AppTextField(
            controller: _district,
            label: l10n.district,
            icon: Icons.place_outlined,
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () =>
                      Navigator.pop(context, const WorkerSearchFilters()),
                  child: Text(l10n.clearFilters),
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.pop(
                    context,
                    WorkerSearchFilters(
                      minRating: _minRating > 0 ? _minRating : null,
                      verifiedOnly: _verifiedOnly,
                      district: _district.text.trim().isEmpty
                          ? null
                          : _district.text.trim(),
                    ),
                  ),
                  child: Text(l10n.applyFilters),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
