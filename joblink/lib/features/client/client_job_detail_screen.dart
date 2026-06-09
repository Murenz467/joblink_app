import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job.dart';
import '../../models/job_activity.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';
import '../widgets/job_timeline_widget.dart';
import '../widgets/user_avatar.dart';
import '../shared/disputes_screen.dart';

class ClientJobDetailScreen extends ConsumerStatefulWidget {
  const ClientJobDetailScreen({
    super.key,
    required this.jobId,
    this.initialJob,
  });

  final int jobId;
  final Job? initialJob;

  @override
  ConsumerState<ClientJobDetailScreen> createState() =>
      _ClientJobDetailScreenState();
}

class _ClientJobDetailScreenState extends ConsumerState<ClientJobDetailScreen> {
  Job? _job;
  List<JobApplication>? _applications;
  List<JobActivity>? _timeline;
  bool _loading = true;
  String? _error;
  bool _actionLoading = false;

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
      final job = await ref.read(jobServiceProvider).getJob(widget.jobId);
      final apps =
          await ref.read(jobServiceProvider).getJobApplications(widget.jobId);
      final timeline =
          await ref.read(jobServiceProvider).getJobTimeline(widget.jobId);
      if (mounted) {
        setState(() {
          _job = job;
          _applications = apps;
          _timeline = timeline;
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

  Future<void> _runAction(Future<void> Function() action) async {
    setState(() => _actionLoading = true);
    try {
      await action();
      ref.invalidate(unreadNotificationCountProvider);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e is String ? e : 'Something went wrong. Try again.'),
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _actionLoading = false);
    }
  }

  Future<void> _showRateDialog() async {
    final l10n = AppLocalizations.of(context);
    final worker = _job?.worker;
    if (worker == null) return;

    var rating = 5;
    final comment = TextEditingController();

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(l10n.rateWorker),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(worker.user.fullName),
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
      await _runAction(() => ref.read(jobServiceProvider).submitReview(
            widget.jobId,
            revieweeId: worker.user.id,
            rating: rating,
            comment: comment.text.trim(),
          ));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.reviewSubmitted)),
        );
      }
    }
    comment.dispose();
  }

  Future<void> _messageWorker() async {
    final worker = _job?.worker;
    if (worker == null) return;
    try {
      final convo = await ref
          .read(chatServiceProvider)
          .startConversation(worker.user.id);
      if (mounted) {
        context.push(
          '/client/chat/${convo.id}',
          extra: worker.user,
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

    return Scaffold(
      appBar: AppPageHeader(
        title: job?.title ?? l10n.myJobs,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: _loading && job == null
          ? const LoadingView()
          : _error != null && job == null
              ? ErrorView(message: _error!, onRetry: _load)
              : job == null
                  ? EmptyState(
                      icon: Icons.work_off_outlined,
                      message: l10n.errorGeneric,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _load,
                      child: ListView(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        children: [
                          JobCard(
                            title: job.title,
                            category: job.categoryName,
                            district: job.district,
                            budget: job.budget,
                            status: job.status,
                            isEmergency: job.isEmergency,
                            workStart: job.scheduledDate,
                            workEnd: job.workEndDate,
                          ),
                          const SizedBox(height: AppSpacing.md),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(AppSpacing.md),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(AppRadius.lg),
                              border: Border.all(color: AppColors.border),
                            ),
                            child: Text(job.description),
                          ),
                          if (job.scheduledDate != null ||
                              job.workEndDate != null) ...[
                            const SizedBox(height: AppSpacing.sm),
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 16,
                                  color: AppColors.textSecondary,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  job.scheduledDate != null &&
                                          job.workEndDate != null
                                      ? '${_formatDate(job.scheduledDate)} – ${_formatDate(job.workEndDate)}'
                                      : _formatDate(
                                          job.scheduledDate ?? job.workEndDate),
                                  style:
                                      Theme.of(context).textTheme.bodyMedium,
                                ),
                              ],
                            ),
                          ],
                          if (job.paymentStatus != 'unpaid') ...[
                            const SizedBox(height: AppSpacing.md),
                            StatusChip(
                              label: paymentStatusLabel(
                                job.paymentStatus,
                                l10n,
                              ),
                              color: paymentStatusColor(job.paymentStatus),
                            ),
                            if (job.paymentStatus == 'held') ...[
                              const SizedBox(height: AppSpacing.sm),
                              Text(
                                l10n.escrowInfo,
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ],
                          ],
                          if (job.worker != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            Text(
                              l10n.hiredWorker,
                              style: Theme.of(context).textTheme.titleMedium,
                            ),
                            const SizedBox(height: AppSpacing.sm),
                            _WorkerSummary(worker: job.worker!),
                            if (job.status == 'accepted' ||
                                job.status == 'in_progress' ||
                                job.status == 'completed') ...[
                              const SizedBox(height: AppSpacing.sm),
                              OutlinedButton.icon(
                                onPressed: _messageWorker,
                                icon: const Icon(Icons.chat_bubble_outline_rounded),
                                label: Text(l10n.messageWorker),
                              ),
                            ],
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          _StatusActions(
                            job: job,
                            loading: _actionLoading,
                            onStart: () => _runAction(() => ref
                                .read(jobServiceProvider)
                                .updateJobStatus(job.id, 'in_progress')),
                            onComplete: () => _runAction(() => ref
                                .read(jobServiceProvider)
                                .updateJobStatus(job.id, 'completed')),
                            onRate: _showRateDialog,
                            onCancel: () => _runAction(() => ref
                                .read(jobServiceProvider)
                                .updateJobStatus(job.id, 'cancelled')),
                          ),
                          if (job.status == 'completed' &&
                              job.paymentStatus == 'held') ...[
                            const SizedBox(height: AppSpacing.sm),
                            PrimaryButton(
                              label: l10n.releasePayment,
                              loading: _actionLoading,
                              onPressed: () => _runAction(() async {
                                await ref
                                    .read(jobServiceProvider)
                                    .releasePayment(job.id);
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(l10n.paymentReleasedSuccess),
                                    ),
                                  );
                                }
                              }),
                            ),
                          ],
                          if (job.worker != null &&
                              job.status != 'posted' &&
                              job.status != 'cancelled') ...[
                            const SizedBox(height: AppSpacing.sm),
                            OutlinedButton.icon(
                              onPressed: _actionLoading
                                  ? null
                                  : () => showOpenDisputeDialog(
                                        context: context,
                                        ref: ref,
                                        reportedUserId: job.worker!.user.id,
                                        jobId: job.id,
                                        reportedName: job.worker!.user.fullName,
                                        onSubmitted: _load,
                                      ),
                              icon: const Icon(Icons.gavel_rounded),
                              label: Text(l10n.openDispute),
                            ),
                          ],
                          if (job.completionProof != null) ...[
                            const SizedBox(height: AppSpacing.lg),
                            SectionHeader(title: l10n.workCompletionProof),
                            const SizedBox(height: AppSpacing.sm),
                            _CompletionProofCard(proof: job.completionProof!),
                          ],
                          const SizedBox(height: AppSpacing.lg),
                          SectionHeader(title: l10n.jobTimeline),
                          const SizedBox(height: AppSpacing.sm),
                          JobTimelineWidget(activities: _timeline ?? []),
                          if (job.status == 'posted' ||
                              (_applications != null &&
                                  _applications!.isNotEmpty)) ...[
                            const SizedBox(height: AppSpacing.lg),
                            SectionHeader(
                              title: l10n.applications,
                              subtitle: job.status == 'posted'
                                  ? l10n.manageApplications
                                  : l10n.applicationStatus,
                            ),
                            if (_applications == null || _applications!.isEmpty)
                              EmptyState(
                                icon: Icons.people_outline_rounded,
                                message: l10n.noApplicationsYet,
                              )
                            else
                              ..._applications!.map(
                                (app) => _ApplicationCard(
                                  application: app,
                                  loading: _actionLoading,
                                  canReview: job.status == 'posted',
                                  onAccept: () => _runAction(() => ref
                                      .read(jobServiceProvider)
                                      .acceptApplication(app.id)),
                                  onReject: () => _runAction(() => ref
                                      .read(jobServiceProvider)
                                      .rejectApplication(app.id)),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
    );
  }
}

class _CompletionProofCard extends StatelessWidget {
  const _CompletionProofCard({required this.proof});

  final JobCompletionProof proof;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (proof.completionNote.isNotEmpty)
            Text(proof.completionNote),
          if (proof.photoUrls.isNotEmpty) ...[
            if (proof.completionNote.isNotEmpty)
              const SizedBox(height: AppSpacing.sm),
            SizedBox(
              height: 100,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: proof.photoUrls.length,
                separatorBuilder: (_, __) =>
                    const SizedBox(width: AppSpacing.sm),
                itemBuilder: (_, i) => ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Image.network(
                    proof.photoUrls[i],
                    width: 100,
                    height: 100,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      width: 100,
                      color: AppColors.border,
                      child: const Icon(Icons.broken_image_outlined),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _WorkerSummary extends StatelessWidget {
  const _WorkerSummary({required this.worker});

  final dynamic worker;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Row(
          children: [
            UserAvatar(
              name: worker.user.fullName,
              photoUrl: worker.user.profilePhoto,
              radius: 26,
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    worker.user.fullName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  Text(worker.skillCategory),
                  Text(
                    '★ ${worker.averageRating.toStringAsFixed(1)} (${worker.totalReviews})',
                    style: const TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusActions extends StatelessWidget {
  const _StatusActions({
    required this.job,
    required this.loading,
    required this.onStart,
    required this.onComplete,
    required this.onRate,
    required this.onCancel,
  });

  final Job job;
  final bool loading;
  final VoidCallback onStart;
  final VoidCallback onComplete;
  final VoidCallback onRate;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final children = <Widget>[];

    switch (job.status) {
      case 'accepted':
        children.add(PrimaryButton(
          label: l10n.startJob,
          loading: loading,
          onPressed: onStart,
        ));
      case 'in_progress':
        children.add(PrimaryButton(
          label: l10n.markComplete,
          loading: loading,
          onPressed: onComplete,
        ));
      case 'completed':
        if (job.worker != null) {
          children.add(PrimaryButton(
            label: l10n.rateWorker,
            loading: loading,
            onPressed: onRate,
          ));
        }
      case 'posted':
        children.add(OutlinedButton(
          onPressed: loading ? null : onCancel,
          child: Text(l10n.cancelJob),
        ));
    }

    if (children.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) const SizedBox(height: AppSpacing.sm),
          children[i],
        ],
      ],
    );
  }
}

class _ApplicationCard extends StatelessWidget {
  const _ApplicationCard({
    required this.application,
    required this.loading,
    required this.canReview,
    required this.onAccept,
    required this.onReject,
  });

  final JobApplication application;
  final bool loading;
  final bool canReview;
  final VoidCallback onAccept;
  final VoidCallback onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final worker = application.worker;
    if (worker == null) return const SizedBox.shrink();

    final isPending = application.status == 'pending';

    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: AppColors.border),
        boxShadow: AppShadows.card,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              UserAvatar(
                name: worker.user.fullName,
                photoUrl: worker.user.profilePhoto,
                radius: 22,
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Text(
                  worker.user.fullName,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              StatusChip(
                label: application.status.toUpperCase(),
                color: isPending ? AppColors.accent : AppColors.primary,
              ),
            ],
          ),
          Text(worker.skillCategory),
          if (application.proposedRate != null)
            Text(
              '${l10n.budget}: ${application.proposedRate!.toStringAsFixed(0)} RWF',
            ),
          if (application.coverNote != null &&
              application.coverNote!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Text(application.coverNote!),
            ),
          if (isPending && canReview) ...[
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: loading ? null : onReject,
                    child: Text(l10n.reject),
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: FilledButton(
                    onPressed: loading ? null : onAccept,
                    child: Text(l10n.accept),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
