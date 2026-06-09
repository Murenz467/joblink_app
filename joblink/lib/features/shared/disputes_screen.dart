import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_report.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';

class DisputesScreen extends ConsumerStatefulWidget {
  const DisputesScreen({super.key});

  @override
  ConsumerState<DisputesScreen> createState() => _DisputesScreenState();
}

class _DisputesScreenState extends ConsumerState<DisputesScreen> {
  List<JobReport>? _reports;
  bool _loading = true;
  String? _error;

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
      final list = await ref.read(jobServiceProvider).getMyReports();
      if (mounted) {
        setState(() {
          _reports = list;
          _loading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _error = e.toString();
          _loading = false;
        });
      }
    }
  }

  String _reasonLabel(String reason, AppLocalizations l10n) {
    switch (reason) {
      case 'fraud':
        return l10n.reportFraud;
      case 'no_show':
        return l10n.reportNoShow;
      case 'bad_behavior':
        return l10n.reportBadBehavior;
      case 'poor_work':
        return l10n.reportPoorWork;
      case 'fake_profile':
        return l10n.reportFakeProfile;
      default:
        return l10n.reportOther;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.disputesCenter,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _reports == null || _reports!.isEmpty
                  ? EmptyState(
                      icon: Icons.gavel_rounded,
                      message: l10n.noDisputesYet,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: _reports!.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final r = _reports![index];
                          return Container(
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
                                    Expanded(
                                      child: Text(
                                        _reasonLabel(r.reason, l10n),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    StatusChip(
                                      label: r.status.toUpperCase(),
                                      color: r.status == 'pending'
                                          ? AppColors.accent
                                          : AppColors.primary,
                                    ),
                                  ],
                                ),
                                if (r.jobTitle != null) ...[
                                  const SizedBox(height: 4),
                                  Text('${l10n.jobs}: ${r.jobTitle}'),
                                ],
                                if (r.reportedUserName != null)
                                  Text(
                                    '${l10n.reportedUser}: ${r.reportedUserName}',
                                  ),
                                const SizedBox(height: AppSpacing.sm),
                                Text(r.description),
                                if (r.evidenceUrls.isNotEmpty) ...[
                                  const SizedBox(height: AppSpacing.sm),
                                  SizedBox(
                                    height: 72,
                                    child: ListView.separated(
                                      scrollDirection: Axis.horizontal,
                                      itemCount: r.evidenceUrls.length,
                                      separatorBuilder: (_, __) =>
                                          const SizedBox(width: 8),
                                      itemBuilder: (_, i) => ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.network(
                                          r.evidenceUrls[i],
                                          width: 72,
                                          height: 72,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                                const SizedBox(height: AppSpacing.sm),
                                Text(
                                  DateFormat('MMM d, yyyy · HH:mm')
                                      .format(r.createdAt),
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(
                                        color: AppColors.textSecondary,
                                      ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}

Future<void> showOpenDisputeDialog({
  required BuildContext context,
  required WidgetRef ref,
  required int reportedUserId,
  required int? jobId,
  required String reportedName,
  VoidCallback? onSubmitted,
}) async {
  final l10n = AppLocalizations.of(context);
  final description = TextEditingController();
  final picker = ImagePicker();
  var reason = 'poor_work';
  XFile? evidencePhoto;

  final submitted = await showDialog<bool>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setDialogState) => AlertDialog(
        title: Text(l10n.openDispute),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('${l10n.reportedUser}: $reportedName'),
              const SizedBox(height: AppSpacing.md),
              DropdownButtonFormField<String>(
                initialValue: reason,
                decoration: InputDecoration(labelText: l10n.disputeReason),
                items: [
                  DropdownMenuItem(
                    value: 'poor_work',
                    child: Text(l10n.reportPoorWork),
                  ),
                  DropdownMenuItem(
                    value: 'no_show',
                    child: Text(l10n.reportNoShow),
                  ),
                  DropdownMenuItem(
                    value: 'fraud',
                    child: Text(l10n.reportFraud),
                  ),
                  DropdownMenuItem(
                    value: 'bad_behavior',
                    child: Text(l10n.reportBadBehavior),
                  ),
                  DropdownMenuItem(
                    value: 'fake_profile',
                    child: Text(l10n.reportFakeProfile),
                  ),
                  DropdownMenuItem(
                    value: 'other',
                    child: Text(l10n.reportOther),
                  ),
                ],
                onChanged: (v) => setDialogState(() => reason = v ?? 'other'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextField(
                controller: description,
                decoration: InputDecoration(
                  labelText: l10n.disputeDetails,
                  hintText: l10n.disputeDetailsHint,
                ),
                maxLines: 4,
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton.icon(
                onPressed: () async {
                  final file = await picker.pickImage(
                    source: ImageSource.gallery,
                    imageQuality: 85,
                  );
                  if (file != null) {
                    setDialogState(() => evidencePhoto = file);
                  }
                },
                icon: const Icon(Icons.photo_outlined),
                label: Text(
                  evidencePhoto == null
                      ? l10n.addEvidencePhoto
                      : l10n.photoSelected,
                ),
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

  if (submitted == true && context.mounted) {
    try {
      await ref.read(jobServiceProvider).submitReport(
            reportedUserId: reportedUserId,
            jobId: jobId,
            reason: reason,
            description: description.text.trim(),
            evidencePhoto:
                evidencePhoto != null ? File(evidencePhoto!.path) : null,
          );
      onSubmitted?.call();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.disputeSubmitted)),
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
  description.dispose();
}
