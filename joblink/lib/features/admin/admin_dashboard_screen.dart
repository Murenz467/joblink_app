import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/admin_stats.dart';
import '../../models/job_report.dart';
import '../../models/user.dart';
import '../../models/verification_request.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';

class AdminDashboardScreen extends ConsumerStatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  ConsumerState<AdminDashboardScreen> createState() =>
      _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends ConsumerState<AdminDashboardScreen>
    with SingleTickerProviderStateMixin {
  late final TabController _tabs;
  AdminStats? _stats;
  List<JobReport>? _reports;
  List<VerificationRequestModel>? _verifications;
  List<UserModel>? _users;
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _loadAll();
  }

  @override
  void dispose() {
    _tabs.dispose();
    super.dispose();
  }

  Future<void> _loadAll() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final admin = ref.read(adminServiceProvider);
      final results = await Future.wait([
        admin.getStats(),
        admin.getReports(status: 'pending'),
        admin.getPendingVerifications(),
        admin.getUsers(),
      ]);
      if (mounted) {
        setState(() {
          _stats = results[0] as AdminStats;
          _reports = results[1] as List<JobReport>;
          _verifications = results[2] as List<VerificationRequestModel>;
          _users = results[3] as List<UserModel>;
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

  Future<void> _resolveReport(JobReport report, String action) async {
    final l10n = AppLocalizations.of(context);
    final note = TextEditingController();
    var paymentAction = 'none';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text(
            action == 'resolve' ? l10n.resolveDispute : l10n.dismissDispute,
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: note,
                decoration: InputDecoration(
                  labelText: l10n.adminNote,
                  hintText: l10n.adminNoteHint,
                ),
                maxLines: 3,
              ),
              const SizedBox(height: AppSpacing.sm),
              DropdownButtonFormField<String>(
                initialValue: paymentAction,
                decoration: InputDecoration(labelText: l10n.paymentDecision),
                items: [
                  DropdownMenuItem(
                    value: 'none',
                    child: Text(l10n.noPaymentChange),
                  ),
                  DropdownMenuItem(
                    value: 'release',
                    child: Text(l10n.releaseToWorker),
                  ),
                  DropdownMenuItem(
                    value: 'refund',
                    child: Text(l10n.refundClient),
                  ),
                ],
                onChanged: (v) =>
                    setDialogState(() => paymentAction = v ?? 'none'),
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
              child: Text(l10n.confirm),
            ),
          ],
        ),
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(adminServiceProvider).resolveReport(
              report.id,
              action: action,
              note: note.text.trim(),
              paymentAction: paymentAction,
            );
        await _loadAll();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.disputeUpdated)),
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

  Future<void> _reviewVerification(
    VerificationRequestModel vr,
    String action,
  ) async {
    final l10n = AppLocalizations.of(context);
    final note = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          action == 'approve'
              ? l10n.approveVerification
              : l10n.rejectVerification,
        ),
        content: TextField(
          controller: note,
          decoration: InputDecoration(
            labelText: l10n.adminNote,
            hintText: l10n.adminNoteHint,
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      try {
        await ref.read(adminServiceProvider).reviewVerification(
              vr.id,
              action: action,
              note: note.text.trim(),
            );
        await _loadAll();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.verificationUpdated)),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.adminDashboard,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            onPressed: _loadAll,
          ),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _loadAll)
              : Column(
                  children: [
                    TabBar(
                      controller: _tabs,
                      labelColor: AppColors.primary,
                      tabs: [
                        Tab(text: l10n.overview),
                        Tab(text: '${l10n.disputes} (${_reports?.length ?? 0})'),
                        Tab(
                          text:
                              '${l10n.verifications} (${_verifications?.length ?? 0})',
                        ),
                        Tab(text: l10n.users),
                      ],
                    ),
                    Expanded(
                      child: TabBarView(
                        controller: _tabs,
                        children: [
                          _OverviewTab(stats: _stats!),
                          _DisputesTab(
                            reports: _reports ?? [],
                            onResolve: (r) => _resolveReport(r, 'resolve'),
                            onDismiss: (r) => _resolveReport(r, 'dismiss'),
                          ),
                          _VerificationsTab(
                            items: _verifications ?? [],
                            onApprove: (v) => _reviewVerification(v, 'approve'),
                            onReject: (v) => _reviewVerification(v, 'reject'),
                          ),
                          _UsersTab(
                            users: _users ?? [],
                            onManage: (user, action) async {
                              try {
                                await ref
                                    .read(adminServiceProvider)
                                    .manageUser(user.id, action);
                                await _loadAll();
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(e.toString())),
                                  );
                                }
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
    );
  }
}

class _OverviewTab extends StatelessWidget {
  const _OverviewTab({required this.stats});
  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        Text(
          l10n.platformOverview,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const SizedBox(height: AppSpacing.md),
        _StatGrid(stats: stats),
        const SizedBox(height: AppSpacing.lg),
        if (stats.pendingDisputes > 0 || stats.pendingVerifications > 0)
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: BorderRadius.circular(AppRadius.lg),
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.needsAttention,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                if (stats.pendingDisputes > 0)
                  Text('• ${stats.pendingDisputes} ${l10n.pendingDisputes}'),
                if (stats.pendingVerifications > 0)
                  Text(
                    '• ${stats.pendingVerifications} ${l10n.pendingVerifications}',
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _StatGrid extends StatelessWidget {
  const _StatGrid({required this.stats});
  final AdminStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final items = [
      _StatItem(l10n.totalUsers, stats.usersTotal, Icons.people_outline),
      _StatItem(l10n.workers, stats.workersTotal, Icons.engineering_outlined),
      _StatItem(l10n.clients, stats.clientsTotal, Icons.person_outline),
      _StatItem(l10n.jobs, stats.jobsTotal, Icons.work_outline),
      _StatItem(l10n.activeJobs, stats.jobsActive, Icons.play_circle_outline),
      _StatItem(l10n.completed, stats.jobsCompleted, Icons.check_circle_outline),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: AppSpacing.sm,
      crossAxisSpacing: AppSpacing.sm,
      childAspectRatio: 1.6,
      children: items
          .map(
            (item) => Container(
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(AppRadius.lg),
                border: Border.all(color: AppColors.border),
                boxShadow: AppShadows.card,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(item.icon, color: AppColors.primary, size: 22),
                  const Spacer(),
                  Text(
                    '${item.value}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                          color: AppColors.primary,
                        ),
                  ),
                  Text(item.label, style: Theme.of(context).textTheme.bodySmall),
                ],
              ),
            ),
          )
          .toList(),
    );
  }
}

class _StatItem {
  const _StatItem(this.label, this.value, this.icon);
  final String label;
  final int value;
  final IconData icon;
}

class _DisputesTab extends StatelessWidget {
  const _DisputesTab({
    required this.reports,
    required this.onResolve,
    required this.onDismiss,
  });

  final List<JobReport> reports;
  final void Function(JobReport) onResolve;
  final void Function(JobReport) onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (reports.isEmpty) {
      return EmptyState(
        icon: Icons.gavel_rounded,
        message: l10n.noPendingDisputes,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: reports.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final r = reports[index];
        return _AdminCard(
          title: r.reason.toUpperCase(),
          subtitle: r.description,
          meta: [
            if (r.reporterName != null) '${l10n.reporter}: ${r.reporterName}',
            if (r.reportedUserName != null)
              '${l10n.reportedUser}: ${r.reportedUserName}',
            if (r.jobTitle != null) '${l10n.jobs}: ${r.jobTitle}',
            DateFormat('MMM d, yyyy').format(r.createdAt),
          ].join(' · '),
          actions: [
            OutlinedButton(
              onPressed: () => onDismiss(r),
              child: Text(l10n.dismiss),
            ),
            FilledButton(
              onPressed: () => onResolve(r),
              child: Text(l10n.resolve),
            ),
          ],
        );
      },
    );
  }
}

class _VerificationsTab extends StatelessWidget {
  const _VerificationsTab({
    required this.items,
    required this.onApprove,
    required this.onReject,
  });

  final List<VerificationRequestModel> items;
  final void Function(VerificationRequestModel) onApprove;
  final void Function(VerificationRequestModel) onReject;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (items.isEmpty) {
      return EmptyState(
        icon: Icons.verified_user_outlined,
        message: l10n.noPendingVerifications,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: items.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final v = items[index];
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (v.idPhoto.isNotEmpty || v.selfiePhoto.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                child: Row(
                  children: [
                    if (v.idPhoto.isNotEmpty)
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Image.network(
                            v.idPhoto!,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                    if (v.idPhoto.isNotEmpty && v.selfiePhoto.isNotEmpty)
                      const SizedBox(width: AppSpacing.sm),
                    if (v.selfiePhoto.isNotEmpty)
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppRadius.md),
                          child: Image.network(
                            v.selfiePhoto!,
                            height: 100,
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            _AdminCard(
              title: v.workerName,
              subtitle: '${v.workerPhone} · ${v.workerDistrict}',
              meta: v.idNumber != null ? 'ID: ${v.idNumber}' : l10n.verificationPending,
              actions: [
                OutlinedButton(
                  onPressed: () => onReject(v),
                  child: Text(l10n.reject),
                ),
                FilledButton(
                  onPressed: () => onApprove(v),
                  child: Text(l10n.approve),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _UsersTab extends StatelessWidget {
  const _UsersTab({
    required this.users,
    required this.onManage,
  });

  final List<UserModel> users;
  final void Function(UserModel user, String action) onManage;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (users.isEmpty) {
      return EmptyState(
        icon: Icons.people_outline,
        message: l10n.noResults,
      );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(AppSpacing.lg),
      itemCount: users.length,
      separatorBuilder: (_, __) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final u = users[index];
        return _AdminCard(
          title: u.fullName,
          subtitle: u.email,
          meta: '${u.role} · ${u.phoneNumber}${u.isActive ? '' : ' · BANNED'}',
          actions: [
            if (u.isActive)
              OutlinedButton(
                onPressed: () => onManage(u, 'ban'),
                child: Text(l10n.banUser),
              )
            else
              FilledButton(
                onPressed: () => onManage(u, 'activate'),
                child: Text(l10n.activateUser),
              ),
          ],
        );
      },
    );
  }
}

class _AdminCard extends StatelessWidget {
  const _AdminCard({
    required this.title,
    required this.subtitle,
    required this.meta,
    required this.actions,
  });

  final String title;
  final String subtitle;
  final String meta;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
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
          Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(subtitle),
          const SizedBox(height: 4),
          Text(
            meta,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              for (var i = 0; i < actions.length; i++) ...[
                if (i > 0) const SizedBox(width: AppSpacing.sm),
                Expanded(child: actions[i]),
              ],
            ],
          ),
        ],
      ),
    );
  }
}
