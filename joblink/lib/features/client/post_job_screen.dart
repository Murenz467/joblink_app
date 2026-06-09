import 'package:flutter/material.dart';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:go_router/go_router.dart';

import '../../core/config/app_config.dart';

import '../../core/l10n/app_localizations.dart';

import '../../core/theme/app_theme.dart';

import '../../models/job.dart';
import '../../models/job_category.dart';

import '../../providers/app_providers.dart';

import '../../services/auth_exception.dart';

import '../widgets/app_components.dart';

import '../widgets/app_widgets.dart';

import '../shared/location_map_widget.dart';



class PostJobScreen extends ConsumerStatefulWidget {

  const PostJobScreen({super.key});



  @override

  ConsumerState<PostJobScreen> createState() => _PostJobScreenState();

}



class _PostJobScreenState extends ConsumerState<PostJobScreen> {

  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();

  final _description = TextEditingController();

  final _budget = TextEditingController();

  final _district = TextEditingController(text: AppConfig.defaultDistrict);

  List<JobCategory>? _categories;

  int? _selectedCategory;

  String _payment = 'cash';

  bool _emergency = false;

  DateTime? _workStart;

  DateTime? _workEnd;

  bool _loading = false;

  bool _loadingCategories = true;

  String? _error;

  String? _categoryError;

  double _jobLat = AppConfig.defaultLat;

  double _jobLon = AppConfig.defaultLon;

  bool _jobLocationReady = false;



  @override

  void initState() {

    super.initState();

    _loadCategories();

    _initJobLocation();

  }



  Future<void> _initJobLocation() async {

    final user = ref.read(authProvider).user;

    if (user?.latitude != null && user?.longitude != null) {

      setState(() {

        _jobLat = user!.latitude!;

        _jobLon = user.longitude!;

        _jobLocationReady = true;

      });

      return;

    }

    final loc = await ref.read(locationServiceProvider).resolveLocation(user: user);

    if (mounted) {

      setState(() {

        _jobLat = loc.lat;

        _jobLon = loc.lon;

        _jobLocationReady = true;

      });

    }

  }



  Future<void> _loadCategories() async {

    setState(() {

      _loadingCategories = true;

      _categoryError = null;

    });

    try {

      final cats = await ref.read(jobServiceProvider).getCategories();

      if (!mounted) return;

      setState(() {

        _categories = cats;

        _loadingCategories = false;

        if (cats.isNotEmpty) {

          _selectedCategory ??= cats.first.id;

        } else {

          _categoryError = AppLocalizations.of(context).noCategories;

        }

      });

    } catch (e) {

      if (mounted) {

        setState(() {

          _categoryError = e.toString();

          _loadingCategories = false;

        });

      }

    }

  }



  @override

  void dispose() {

    _title.dispose();

    _description.dispose();

    _budget.dispose();

    _district.dispose();

    super.dispose();

  }



  Future<void> _pickDate({required bool isStart}) async {

    final now = DateTime.now();

    final initial = isStart

        ? (_workStart ?? now)

        : (_workEnd ?? _workStart ?? now);

    final picked = await showDatePicker(

      context: context,

      initialDate: initial,

      firstDate: now.subtract(const Duration(days: 1)),

      lastDate: now.add(const Duration(days: 365 * 2)),

    );

    if (picked != null) {

      setState(() {

        if (isStart) {

          _workStart = picked;

          if (_workEnd != null && _workEnd!.isBefore(picked)) {

            _workEnd = picked;

          }

        } else {

          _workEnd = picked;

        }

      });

    }

  }



  String _formatDate(DateTime? date) {

    if (date == null) return AppLocalizations.of(context).selectDate;

    return '${date.day}/${date.month}/${date.year}';

  }



  Future<void> _submit() async {

    final l10n = AppLocalizations.of(context);

    if (!_formKey.currentState!.validate()) return;



    final user = ref.read(authProvider).user;

    if (user?.isWorker == true) {

      setState(() => _error = l10n.clientsOnlyPost);

      return;

    }



    if (_selectedCategory == null) {

      setState(() => _error = l10n.selectCategory);

      return;

    }



    if (_workStart == null || _workEnd == null) {

      setState(() => _error = l10n.selectDate);

      return;

    }



    if (_workEnd!.isBefore(_workStart!)) {

      setState(() => _error = l10n.endDateBeforeStart);

      return;

    }



    setState(() {

      _loading = true;

      _error = null;

    });



    try {

      await ref.read(jobServiceProvider).createJob({

        'title': _title.text.trim(),

        'description': _description.text.trim(),

        'category': _selectedCategory,

        'latitude': _jobLat,

        'longitude': _jobLon,

        'district': _district.text.trim().isNotEmpty

            ? _district.text.trim()

            : AppConfig.defaultDistrict,

        'budget': double.tryParse(_budget.text.trim()),

        'payment_method': _payment,

        'is_emergency': _emergency,

        'scheduled_date': _workStart!.toIso8601String().split('T').first,

        'work_end_date': _workEnd!.toIso8601String().split('T').first,

      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(content: Text(l10n.jobPosted)),

      );

      context.go('/client/jobs');

    } on AuthException catch (e) {

      setState(() => _error = e.message);

    } catch (e) {

      setState(() => _error = e.toString());

    } finally {

      if (mounted) setState(() => _loading = false);

    }

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context);



    return Scaffold(

      appBar: AppPageHeader(

        title: l10n.postJob,

        leading: IconButton(

          icon: const Icon(Icons.arrow_back_rounded),

          onPressed: () => context.pop(),

        ),

      ),

      body: SingleChildScrollView(

        padding: const EdgeInsets.all(AppSpacing.lg),

        child: Form(

          key: _formKey,

          child: AuthFormCard(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.stretch,

              children: [

                AppTextField(

                  controller: _title,

                  label: l10n.jobTitle,

                  icon: Icons.title_rounded,

                  validator: (v) =>

                      v == null || v.trim().isEmpty ? l10n.jobTitle : null,

                ),

                const SizedBox(height: AppSpacing.md),

                AppTextField(

                  controller: _description,

                  label: l10n.description,

                  icon: Icons.notes_rounded,

                  maxLines: 4,

                  validator: (v) =>

                      v == null || v.trim().isEmpty ? l10n.description : null,

                ),

                const SizedBox(height: AppSpacing.md),

                if (_loadingCategories)

                  const Padding(

                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),

                    child: Center(

                      child: SizedBox(

                        width: 24,

                        height: 24,

                        child: CircularProgressIndicator(strokeWidth: 2),

                      ),

                    ),

                  )

                else if (_categoryError != null)

                  ErrorBanner(message: _categoryError!)

                else if (_categories != null && _categories!.isNotEmpty)

                  DropdownButtonFormField<int>(

                    initialValue: _selectedCategory,

                    decoration: InputDecoration(labelText: l10n.categories),

                    items: _categories!

                        .map(

                          (c) => DropdownMenuItem(

                            value: c.id,

                            child: Text(c.name),

                          ),

                        )

                        .toList(),

                    onChanged: (v) => setState(() => _selectedCategory = v),

                    validator: (v) => v == null ? l10n.selectCategory : null,

                  ),

                const SizedBox(height: AppSpacing.md),

                AppTextField(

                  controller: _budget,

                  label: l10n.budget,

                  icon: Icons.payments_outlined,

                  keyboardType: TextInputType.number,

                ),

                const SizedBox(height: AppSpacing.md),

                AppTextField(

                  controller: _district,

                  label: l10n.district,

                  icon: Icons.place_outlined,

                  validator: (v) =>

                      v == null || v.trim().isEmpty ? l10n.district : null,

                ),

                const SizedBox(height: AppSpacing.md),

                if (_jobLocationReady)
                  LocationMapSection(
                    title: l10n.jobLocation,
                    latitude: _jobLat,
                    longitude: _jobLon,
                    locationService: ref.read(locationServiceProvider),
                    onLocationChanged: (lat, lon) {
                      setState(() {
                        _jobLat = lat;
                        _jobLon = lon;
                      });
                    },
                  )
                else
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: AppSpacing.md),
                    child: LinearProgressIndicator(minHeight: 2),
                  ),

                const SizedBox(height: AppSpacing.md),

                Material(

                  color: AppColors.surface,

                  borderRadius: BorderRadius.circular(AppRadius.md),

                  child: ListTile(

                    leading: const Icon(Icons.event_rounded),

                    title: Text(l10n.workStartDate),

                    subtitle: Text(_formatDate(_workStart)),

                    trailing: const Icon(Icons.chevron_right_rounded),

                    onTap: () => _pickDate(isStart: true),

                  ),

                ),

                const SizedBox(height: AppSpacing.sm),

                Material(

                  color: AppColors.surface,

                  borderRadius: BorderRadius.circular(AppRadius.md),

                  child: ListTile(

                    leading: const Icon(Icons.event_available_rounded),

                    title: Text(l10n.workEndDate),

                    subtitle: Text(_formatDate(_workEnd)),

                    trailing: const Icon(Icons.chevron_right_rounded),

                    onTap: () => _pickDate(isStart: false),

                  ),

                ),

                const SizedBox(height: AppSpacing.md),

                DropdownButtonFormField<String>(

                  initialValue: _payment,

                  decoration: InputDecoration(labelText: l10n.paymentMethod),

                  items: [

                    DropdownMenuItem(value: 'cash', child: Text(l10n.cash)),

                    DropdownMenuItem(value: 'momo', child: Text(l10n.momo)),

                  ],

                  onChanged: (v) => setState(() => _payment = v ?? 'cash'),

                ),

                const SizedBox(height: AppSpacing.sm),

                Material(

                  color: Colors.transparent,

                  child: SwitchListTile(

                    contentPadding: EdgeInsets.zero,

                    title: Text(l10n.emergency),

                    value: _emergency,

                    activeThumbColor: AppColors.primary,

                    onChanged: (v) => setState(() => _emergency = v),

                  ),

                ),

                if (_error != null) ...[

                  const SizedBox(height: AppSpacing.md),

                  ErrorBanner(message: _error!),

                ],

                const SizedBox(height: AppSpacing.lg),

                PrimaryButton(

                  label: l10n.submit,

                  loading: _loading,

                  onPressed:

                      _loadingCategories || _categories == null || _categories!.isEmpty

                          ? null

                          : _submit,

                ),

              ],

            ),

          ),

        ),

      ),

    );

  }

}



class MyJobsScreen extends ConsumerStatefulWidget {

  const MyJobsScreen({super.key});



  @override

  ConsumerState<MyJobsScreen> createState() => _MyJobsScreenState();

}



class _MyJobsScreenState extends ConsumerState<MyJobsScreen> {

  List<Job>? _jobs;

  String? _error;

  bool _loading = true;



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

      final jobs = await ref.read(jobServiceProvider).getMyJobs();

      setState(() {

        _jobs = jobs;

        _loading = false;

      });

    } catch (e) {
      setState(() {
        _error = e is String ? e : 'Could not load your jobs. Pull down to try again.';
        _loading = false;
      });
    }

  }



  @override

  Widget build(BuildContext context) {

    final l10n = AppLocalizations.of(context);

    return Scaffold(

      appBar: AppPageHeader(title: l10n.myJobs),

      body: _loading

          ? const LoadingView()

          : _error != null

              ? ErrorView(message: _error!, onRetry: _load)

              : _jobs!.isEmpty

                  ? EmptyState(

                      icon: Icons.work_off_outlined,

                      message: l10n.noJobsPosted,

                      actionLabel: l10n.postJob,

                      onAction: () => context.push('/client/post-job'),

                    )

                  : RefreshIndicator(

                      color: AppColors.primary,

                      onRefresh: _load,

                      child: ListView.builder(

                        padding: const EdgeInsets.all(AppSpacing.lg),

                        itemCount: _jobs!.length,

                        itemBuilder: (context, index) {

                          final job = _jobs![index];

                          return JobCard(

                            title: job.title,

                            category: job.categoryName,

                            district: job.district,

                            budget: job.budget,

                            status: job.status,

                            isEmergency: job.isEmergency,

                            workStart: job.scheduledDate,

                            workEnd: job.workEndDate,

                            onTap: () async {
                              await context.push(
                                '/client/job/${job.id}',
                                extra: job,
                              );
                              _load();
                            },

                          );

                        },

                      ),

                    ),

      floatingActionButton: FloatingActionButton.extended(

        onPressed: () => context.push('/client/post-job'),

        icon: const Icon(Icons.add_rounded),

        label: Text(l10n.postJob),

      ),

    );

  }

}


