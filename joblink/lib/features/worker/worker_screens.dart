import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job.dart';
import '../../providers/app_providers.dart';
import '../shared/notification_bell.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';
import '../widgets/dashboard_widgets.dart';
import '../widgets/job_timeline_widget.dart';
import '../widgets/user_avatar.dart';
import '../widgets/portfolio_gallery.dart';
import '../../models/worker_portfolio_item.dart';
import '../shared/disputes_screen.dart';
import '../../models/job_activity.dart';

class WorkerHomeScreen extends ConsumerStatefulWidget {
  const WorkerHomeScreen({super.key});

  @override
  ConsumerState<WorkerHomeScreen> createState() => _WorkerHomeScreenState();
}

class _WorkerHomeScreenState extends ConsumerState<WorkerHomeScreen> {
  List<Job>? _jobs;
  int _applicationCount = 0;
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
      final jobsFuture = ref.read(jobServiceProvider).getPostedJobs();
      final appsFuture = ref.read(jobServiceProvider).getMyApplications();
      final jobs = await jobsFuture;
      final apps = await appsFuture;
      setState(() {
        _jobs = jobs;
        _applicationCount = apps.length;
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
    final user = ref.watch(authProvider).user;
    final featured = _jobs?.take(2).toList() ?? [];
    final openCount = _jobs?.length ?? 0;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : RefreshIndicator(
                  color: AppColors.primary,
                  onRefresh: _load,
                  child: ListView(
                    padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                    children: [
                      WorkerDashboardHero(
                        name: user?.fullName ?? l10n.appName,
                        subtitle: l10n.welcomeWorker,
                        photoUrl: user?.profilePhoto,
                        setupLabel: l10n.completeProfile,
                        onSetupTap: () => context.push('/worker/setup'),
                        actions: [
                          NotificationBellButton(iconColor: Colors.white),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.lg,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            CompactStatsRow(
                              items: [
                                CompactStatItem(
                                  value: '$openCount',
                                  label: l10n.openJobs,
                                  icon: Icons.work_outline_rounded,
                                  color: AppColors.primary,
                                  onTap: () => context.push('/worker/jobs'),
                                ),
                                CompactStatItem(
                                  value: '$_applicationCount',
                                  label: l10n.myApplications,
                                  icon: Icons.assignment_outlined,
                                  color: AppColors.accent,
                                  onTap: () => context.go('/worker/applications'),
                                ),
                              ],
                            ),
                            if (featured.isNotEmpty) ...[
                              const SizedBox(height: AppSpacing.lg),
                              const SizedBox(height: AppSpacing.lg),
                              SectionHeader(
                                title: l10n.newJobNearby,
                                subtitle: l10n.browseJobs,
                                action: TextButton(
                                  onPressed: () => context.push('/worker/jobs'),
                                  child: Text(l10n.seeAll),
                                ),
                              ),
                              ...featured.map(
                                (job) => Padding(
                                  padding: const EdgeInsets.only(
                                    bottom: AppSpacing.sm,
                                  ),
                                  child: CompactJobTile(
                                    job: job,
                                    onTap: () => context.push(
                                      '/worker/job/${job.id}',
                                      extra: job,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}

class WorkerJobDetailScreen extends ConsumerStatefulWidget {
  const WorkerJobDetailScreen({
    super.key,
    required this.jobId,
    this.initialJob,
  });

  final int jobId;
  final Job? initialJob;

  @override
  ConsumerState<WorkerJobDetailScreen> createState() =>
      _WorkerJobDetailScreenState();
}

class _WorkerJobDetailScreenState
    extends ConsumerState<WorkerJobDetailScreen> {
  Job? _job;
  JobApplication? _myApplication;
  List<JobActivity>? _timeline;
  bool _loading = true;
  bool _applyLoading = false;
  bool _rated = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _job = widget.initialJob;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final service = ref.read(jobServiceProvider);
      final results = await Future.wait([
        service.getJob(widget.jobId),
        service.getJobTimeline(widget.jobId),
        service.getMyApplicationForJob(widget.jobId),
      ]);
      if (mounted) {
        setState(() {
          _job = results[0] as Job;
          _timeline = results[1] as List<JobActivity>;
          _myApplication = results[2] as JobApplication?;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e is String ? e : 'Could not load job details.';
          _loading = false;
        });
      }
    }
  }

  bool get _isHiredWorker {
    final job = _job;
    final userId = ref.read(authProvider).user?.id;
    if (job == null || userId == null || job.worker == null) return false;
    return job.worker!.user.id == userId;
  }

  Future<void> _apply() async {
    final l10n = AppLocalizations.of(context);
    final note = TextEditingController();
    final rate = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.apply),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: note,
                decoration: InputDecoration(
                  labelText: l10n.coverNote,
                  hintText: l10n.coverNoteHint,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.md),
              TextField(
                controller: rate,
                decoration: InputDecoration(
                  labelText: l10n.proposedRateOptional,
                ),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.apply),
          ),
        ],
      ),
    );

    if (submitted != true || !mounted) {
      note.dispose();
      rate.dispose();
      return;
    }

    final coverNote = note.text.trim();
    final proposedRate = double.tryParse(rate.text.trim());
    note.dispose();
    rate.dispose();

    setState(() {
      _applyLoading = true;
      _error = null;
    });
    try {
      await ref.read(jobServiceProvider).applyToJob(
            widget.jobId,
            coverNote: coverNote,
            proposedRate: proposedRate,
          );
      ref.invalidate(unreadNotificationCountProvider);
      await _load();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.applicationSent)),
        );
      }
    } catch (e) {
      setState(() => _error = e is String ? e : l10n.errorGeneric);
    } finally {
      if (mounted) setState(() => _applyLoading = false);
    }
  }

  Future<void> _showRateEmployerDialog() async {
    final l10n = AppLocalizations.of(context);
    final job = _job;
    final client = job?.client;
    if (job == null || client == null) return;

    var rating = 5;
    final comment = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.rateEmployer),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(client.fullName),
              const SizedBox(height: AppSpacing.md),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(5, (i) {
                  final star = i + 1;
                  return IconButton(
                    onPressed: () => setDialogState(() => rating = star),
                    icon: Icon(
                      star <= rating
                          ? Icons.star_rounded
                          : Icons.star_outline_rounded,
                      color: AppColors.star,
                      size: 32,
                    ),
                  );
                }),
              ),
              TextField(
                controller: comment,
                decoration: InputDecoration(
                  labelText: l10n.reviewComment,
                  hintText: l10n.reviewCommentHint,
                ),
                maxLines: 3,
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.submit),
            ),
          ],
        ),
      ),
    );

    if (submitted == true && mounted) {
      try {
        await ref.read(jobServiceProvider).submitReview(
              widget.jobId,
              revieweeId: client.id,
              rating: rating,
              comment: comment.text.trim(),
            );
        setState(() => _rated = true);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.reviewSubmitted)),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    }
    comment.dispose();
  }

  Future<void> _submitCompletionProof() async {
    final l10n = AppLocalizations.of(context);
    final note = TextEditingController();
    final picker = ImagePicker();
    XFile? pickedPhoto;

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.submitCompletionProof),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.completionPhotoOptional,
                  style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () async {
                    final picked = await picker.pickImage(
                      source: ImageSource.gallery,
                      maxWidth: 1200,
                      imageQuality: 85,
                    );
                    if (picked != null) {
                      setDialogState(() => pickedPhoto = picked);
                    }
                  },
                  icon: const Icon(Icons.add_photo_alternate_outlined),
                  label: Text(
                    pickedPhoto != null
                        ? l10n.photoSelected
                        : l10n.addPhotoOptional,
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                TextField(
                  controller: note,
                  decoration: InputDecoration(
                    labelText: l10n.completionNote,
                    hintText: l10n.completionNoteHint,
                  ),
                  maxLines: 4,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(l10n.cancel),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(l10n.submit),
            ),
          ],
        ),
      ),
    );

    if (submitted == true && mounted) {
      final text = note.text.trim();
      if (text.isEmpty && pickedPhoto == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.completionProofRequired)),
        );
        note.dispose();
        return;
      }
      try {
        if (pickedPhoto != null) {
          final bytes = await pickedPhoto!.readAsBytes();
          await ref.read(uploadServiceProvider).uploadCompletionProofPhoto(
                jobId: widget.jobId,
                bytes: bytes,
                filename: pickedPhoto!.name,
                completionNote: text.isNotEmpty ? text : null,
              );
        } else {
          await ref.read(jobServiceProvider).submitCompletionProof(
                widget.jobId,
                completionNote: text,
              );
        }
        await _load();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.completionProofSent)),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(e.toString())),
          );
        }
      }
    }
    note.dispose();
  }

  String _formatDate(String? iso) {
    if (iso == null || iso.isEmpty) return '';
    final dt = DateTime.tryParse(iso);
    if (dt == null) return iso;
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final job = _job;

    if (_loading && job == null) {
      return Scaffold(
        appBar: AppPageHeader(
          title: l10n.jobs,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: const LoadingView(),
      );
    }

    if (job == null) {
      return Scaffold(
        appBar: AppPageHeader(
          title: l10n.jobs,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded),
            onPressed: () => context.pop(),
          ),
        ),
        body: ErrorView(message: _error ?? l10n.errorGeneric, onRetry: _load),
      );
    }

    final canApply =
        job.status == 'posted' && _myApplication == null && !_isHiredWorker;
    final canRate = job.status == 'completed' && _isHiredWorker && !_rated;
    final canSubmitProof = _isHiredWorker &&
        (job.status == 'accepted' || job.status == 'in_progress');

    return Scaffold(
      appBar: AppPageHeader(
        title: job.title,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (job.categoryName != null)
              StatusChip(label: job.categoryName!, color: AppColors.primary),
            const SizedBox(height: AppSpacing.md),
            Expanded(
              child: SingleChildScrollView(
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(AppRadius.lg),
                    border: Border.all(color: AppColors.border),
                    boxShadow: AppShadows.card,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        job.description,
                        style: Theme.of(context).textTheme.bodyLarge,
                      ),
                      const SizedBox(height: AppSpacing.lg),
                      _DetailLine(
                        icon: Icons.place_outlined,
                        text: '${l10n.district}: ${job.district}',
                      ),
                      if (job.scheduledDate != null || job.workEndDate != null)
                        _DetailLine(
                          icon: Icons.calendar_today_outlined,
                          text: job.scheduledDate != null &&
                                  job.workEndDate != null
                              ? '${_formatDate(job.scheduledDate)} – ${_formatDate(job.workEndDate)}'
                              : _formatDate(
                                  job.scheduledDate ?? job.workEndDate),
                        ),
                      if (job.budget != null)
                        _DetailLine(
                          icon: Icons.payments_outlined,
                          text:
                              '${l10n.budget}: ${job.budget!.toStringAsFixed(0)} RWF',
                        ),
                      _DetailLine(
                        icon: Icons.account_balance_wallet_outlined,
                        text: '${l10n.paymentMethod}: ${job.paymentMethod}',
                      ),
                      if (job.client != null) ...[
                        const SizedBox(height: AppSpacing.sm),
                        Row(
                          children: [
                            UserAvatar(
                              name: job.client!.fullName,
                              photoUrl: job.client!.profilePhoto,
                              radius: 20,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.client,
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodySmall
                                        ?.copyWith(
                                          color: AppColors.textSecondary,
                                        ),
                                  ),
                                  Text(
                                    job.client!.fullName,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  if (job.client!.employerTotalReviews > 0)
                                    Text(
                                      '${l10n.employerRating}: '
                                      '${job.client!.employerAverageRating.toStringAsFixed(1)} '
                                      '★ (${job.client!.employerTotalReviews})',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (job.paymentStatus != 'unpaid') ...[
                        const SizedBox(height: AppSpacing.sm),
                        StatusChip(
                          label: paymentStatusLabel(job.paymentStatus, l10n),
                          color: paymentStatusColor(job.paymentStatus),
                        ),
                      ],
                      const SizedBox(height: AppSpacing.lg),
                      Text(
                        l10n.jobTimeline,
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      JobTimelineWidget(activities: _timeline ?? []),
                    ],
                  ),
                ),
              ),
            ),
            if (_myApplication != null) ...[
              const SizedBox(height: AppSpacing.md),
              _ApplicationStatusBanner(
                status: _myApplication!.status,
                l10n: l10n,
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: AppSpacing.md),
              ErrorBanner(message: _error!),
            ],
            const SizedBox(height: AppSpacing.md),
            if (canApply)
              PrimaryButton(
                label: l10n.apply,
                loading: _applyLoading,
                onPressed: _apply,
              )
            else if (canSubmitProof) ...[
              OutlinedButton.icon(
                onPressed: _submitCompletionProof,
                icon: const Icon(Icons.photo_camera_outlined),
                label: Text(l10n.submitCompletionProof),
              ),
              if (job.client != null) ...[
                const SizedBox(height: AppSpacing.sm),
                OutlinedButton.icon(
                  onPressed: () => showOpenDisputeDialog(
                    context: context,
                    ref: ref,
                    reportedUserId: job.client!.id,
                    jobId: job.id,
                    reportedName: job.client!.fullName,
                    onSubmitted: _load,
                  ),
                  icon: const Icon(Icons.gavel_rounded),
                  label: Text(l10n.openDispute),
                ),
              ],
            ] else if (canRate)
              PrimaryButton(
                label: l10n.rateEmployer,
                onPressed: _showRateEmployerDialog,
              )
            else if (_isHiredWorker && job.status == 'completed' && _rated)
              Text(
                l10n.reviewSubmitted,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
          ],
        ),
      ),
    );
  }
}

class _ApplicationStatusBanner extends StatelessWidget {
  const _ApplicationStatusBanner({
    required this.status,
    required this.l10n,
  });

  final String status;
  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context) {
    late final String message;
    late final Color color;
    late final IconData icon;

    switch (status) {
      case 'accepted':
        message = l10n.youGotHired;
        color = AppColors.primary;
        icon = Icons.check_circle_outline_rounded;
      case 'rejected':
        message = l10n.applicationRejected;
        color = AppColors.error;
        icon = Icons.cancel_outlined;
      default:
        message = l10n.applicationPending;
        color = AppColors.accent;
        icon = Icons.hourglass_top_rounded;
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: color.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                color: color,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DetailLine extends StatelessWidget {
  const _DetailLine({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 18, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class WorkerProfileSetupScreen extends ConsumerStatefulWidget {
  const WorkerProfileSetupScreen({super.key});

  @override
  ConsumerState<WorkerProfileSetupScreen> createState() =>
      _WorkerProfileSetupScreenState();
}

class _WorkerProfileSetupScreenState
    extends ConsumerState<WorkerProfileSetupScreen> {
  final _bio = TextEditingController();
  final _rate = TextEditingController();
  String? _skill;
  bool _available = true;
  bool _loading = false;
  bool _loadingData = true;
  String? _error;
  List<String> _skills = [];
  List<WorkerPortfolioItem> _portfolio = [];
  bool _uploadingPortfolio = false;

  @override
  void initState() {
    super.initState();
    _init();
  }

  Future<void> _init() async {
    try {
      final cats = await ref.read(jobServiceProvider).getCategories();
      final profile = await ref.read(jobServiceProvider).getWorkerProfile();
      setState(() {
        _skills = cats.map((c) => c.name).toList();
        _skill = profile.skillCategory.isNotEmpty
            ? profile.skillCategory
            : (_skills.isNotEmpty ? _skills.first : null);
        _bio.text = profile.bio;
        if (profile.dailyRate != null) {
          _rate.text = profile.dailyRate!.toStringAsFixed(0);
        }
        _available = profile.isAvailable;
        _portfolio = profile.portfolio;
        _loadingData = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _loadingData = false;
      });
    }
  }

  @override
  void dispose() {
    _bio.dispose();
    _rate.dispose();
    super.dispose();
  }

  Future<void> _addPortfolioPhoto() async {
    final l10n = AppLocalizations.of(context);
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: ImageSource.gallery,
      maxWidth: 1600,
      imageQuality: 85,
    );
    if (picked == null) return;
    setState(() => _uploadingPortfolio = true);
    try {
      final item = await ref.read(uploadServiceProvider).uploadPortfolioPhoto(
            bytes: await picked.readAsBytes(),
            filename: picked.name.trim().isNotEmpty
                ? picked.name
                : 'portfolio_${DateTime.now().millisecondsSinceEpoch}.jpg',
          );
      setState(() => _portfolio = [..._portfolio, item]);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.photoUploaded)),
        );
      }
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _uploadingPortfolio = false);
    }
  }

  Future<void> _deletePortfolioPhoto(WorkerPortfolioItem item) async {
    try {
      await ref.read(uploadServiceProvider).deletePortfolioPhoto(item.id);
      setState(() => _portfolio = _portfolio.where((p) => p.id != item.id).toList());
    } catch (e) {
      if (mounted) setState(() => _error = e.toString());
    }
  }

  Future<void> _save() async {
    if (_skill == null) return;
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await ref.read(jobServiceProvider).updateWorkerProfile({
        'skill_category': _skill,
        'bio': _bio.text.trim(),
        'daily_rate': double.tryParse(_rate.text.trim()),
        'is_available': _available,
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(AppLocalizations.of(context).save)),
        );
        context.pop();
      }
    } catch (e) {
      setState(() => _error = e.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (_loadingData) {
      return const Scaffold(body: LoadingView());
    }
    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.setSkill,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: AuthFormCard(
          child: Column(
            children: [
              DropdownButtonFormField<String>(
                initialValue: _skill,
                decoration: InputDecoration(labelText: l10n.skillCategory),
                items: _skills
                    .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                    .toList(),
                onChanged: (v) => setState(() => _skill = v),
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _rate,
                label: l10n.dailyRate,
                icon: Icons.payments_outlined,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                controller: _bio,
                label: l10n.bio,
                icon: Icons.info_outline_rounded,
                maxLines: 4,
              ),
                Material(
                  color: Colors.transparent,
                  child: SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(l10n.available),
                value: _available,
                activeThumbColor: AppColors.primary,
                    onChanged: (v) => setState(() => _available = v),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              Text(l10n.portfolio,
                  style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: AppSpacing.sm),
              if (_uploadingPortfolio)
                const LinearProgressIndicator(minHeight: 2),
              PortfolioGallery(
                items: _portfolio,
                editable: true,
                onAdd: _addPortfolioPhoto,
                onDelete: _deletePortfolioPhoto,
              ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                l10n.addPortfolioPhoto,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              if (_error != null) ...[
                const SizedBox(height: AppSpacing.md),
                ErrorBanner(message: _error!),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: l10n.save,
                loading: _loading,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class MyApplicationsScreen extends ConsumerStatefulWidget {
  const MyApplicationsScreen({super.key});

  @override
  ConsumerState<MyApplicationsScreen> createState() =>
      _MyApplicationsScreenState();
}

class _MyApplicationsScreenState extends ConsumerState<MyApplicationsScreen> {
  List<JobApplication>? _apps;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final apps = await ref.read(jobServiceProvider).getMyApplications();
      setState(() {
        _apps = apps;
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
      appBar: AppPageHeader(title: l10n.myApplications),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _apps!.isEmpty
                  ? EmptyState(
                      icon: Icons.assignment_outlined,
                      message: l10n.noWorkersFound,
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: _apps!.length,
                  itemBuilder: (context, index) {
                    final app = _apps![index];
                    final job = app.job;
                    if (job == null) return const SizedBox.shrink();
                    return JobCard(
                      title: job.title,
                      category: job.categoryName,
                      district: job.district,
                      budget: job.budget,
                      status: app.status,
                      isEmergency: job.isEmergency,
                      workStart: job.scheduledDate,
                      workEnd: job.workEndDate,
                      onTap: () => context.push(
                        '/worker/job/${job.id}',
                        extra: job,
                      ),
                    );
                  },
                ),
    );
  }
}
