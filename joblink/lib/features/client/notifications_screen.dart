import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/app_notification.dart';
import '../../providers/app_providers.dart';
import '../widgets/app_components.dart';
import '../widgets/app_widgets.dart';

class NotificationsScreen extends ConsumerStatefulWidget {
  const NotificationsScreen({super.key});

  @override
  ConsumerState<NotificationsScreen> createState() =>
      _NotificationsScreenState();
}

/// @deprecated Use [NotificationsScreen]
typedef ClientNotificationsScreen = NotificationsScreen;

class _NotificationsScreenState
    extends ConsumerState<NotificationsScreen> {
  List<AppNotificationModel>? _notifications;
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
      final list =
          await ref.read(notificationServiceProvider).getNotifications();
      if (mounted) {
        setState(() {
          _notifications = list;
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

  Future<void> _markAllRead() async {
    try {
      await ref.read(notificationServiceProvider).markAllAsRead();
      ref.invalidate(unreadNotificationCountProvider);
      await _load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  Future<void> _handleTap(AppNotificationModel notification) async {
    await _markRead(notification);
    if (!mounted) return;

    final isWorker = ref.read(authProvider).user?.isWorker ?? false;
    final jobId = notification.jobId;

    switch (notification.notificationType) {
      case 'new_application':
        if (jobId != null && !isWorker) {
          context.push('/client/job/$jobId');
        }
      case 'application_submitted':
      case 'application_rejected':
      case 'job_accepted':
      case 'job_completed':
        if (jobId != null && isWorker) {
          context.push('/worker/job/$jobId');
        } else if (jobId != null && !isWorker) {
          context.push('/client/job/$jobId');
        }
      case 'job_posted':
      case 'emergency_job':
        if (jobId != null && isWorker) {
          context.push('/worker/job/$jobId');
        }
      case 'new_message':
        break;
    }
  }

  Future<void> _markRead(AppNotificationModel notification) async {
    if (notification.isRead) return;
    try {
      await ref.read(notificationServiceProvider).markAsRead(notification.id);
      ref.invalidate(unreadNotificationCountProvider);
      if (mounted) {
        setState(() {
          _notifications = _notifications
              ?.map(
                (n) => n.id == notification.id
                    ? AppNotificationModel(
                        id: n.id,
                        notificationType: n.notificationType,
                        title: n.title,
                        body: n.body,
                        isRead: true,
                        createdAt: n.createdAt,
                        data: n.data,
                      )
                    : n,
              )
              .toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  IconData _iconForType(String type) {
    switch (type) {
      case 'new_message':
        return Icons.chat_bubble_outline_rounded;
      case 'job_accepted':
      case 'job_completed':
        return Icons.work_outline_rounded;
      case 'application_submitted':
        return Icons.send_outlined;
      case 'application_rejected':
        return Icons.cancel_outlined;
      case 'new_application':
        return Icons.person_add_outlined;
      case 'job_posted':
      case 'emergency_job':
        return Icons.work_outline_rounded;
      default:
        return Icons.notifications_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final unreadCount =
        _notifications?.where((n) => !n.isRead).length ?? 0;

    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.notifications,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (unreadCount > 0)
            TextButton(
              onPressed: _markAllRead,
              child: Text(l10n.markAllRead),
            ),
        ],
      ),
      body: _loading
          ? const LoadingView()
          : _error != null
              ? ErrorView(message: _error!, onRetry: _load)
              : _notifications == null || _notifications!.isEmpty
                  ? EmptyState(
                      icon: Icons.notifications_none_rounded,
                      message: l10n.noNotifications,
                    )
                  : RefreshIndicator(
                      color: AppColors.primary,
                      onRefresh: _load,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(AppSpacing.lg),
                        itemCount: _notifications!.length,
                        separatorBuilder: (_, __) =>
                            const SizedBox(height: AppSpacing.sm),
                        itemBuilder: (context, index) {
                          final item = _notifications![index];
                          return _NotificationTile(
                            icon: _iconForType(item.notificationType),
                            title: item.title,
                            body: item.body,
                            time: DateFormat('MMM d · HH:mm')
                                .format(item.createdAt),
                            isUnread: !item.isRead,
                            onTap: () => _handleTap(item),
                          );
                        },
                      ),
                    ),
    );
  }
}

class _NotificationTile extends StatelessWidget {
  const _NotificationTile({
    required this.icon,
    required this.title,
    required this.body,
    required this.time,
    required this.isUnread,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String body;
  final String time;
  final bool isUnread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: isUnread ? AppColors.primaryLight : AppColors.surface,
      borderRadius: BorderRadius.circular(AppRadius.lg),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        child: Ink(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(
              color: isUnread
                  ? AppColors.primary.withValues(alpha: 0.25)
                  : AppColors.border,
            ),
            boxShadow: AppShadows.card,
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.md),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isUnread
                        ? AppColors.primary.withValues(alpha: 0.12)
                        : AppColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(
                    icon,
                    color: isUnread ? AppColors.primary : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              title,
                              style: TextStyle(
                                fontWeight:
                                    isUnread ? FontWeight.w700 : FontWeight.w600,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isUnread)
                            Container(
                              width: 8,
                              height: 8,
                              decoration: const BoxDecoration(
                                color: AppColors.primary,
                                shape: BoxShape.circle,
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        body,
                        style: Theme.of(context).textTheme.bodyMedium,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        time,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                              fontSize: 11,
                            ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
