import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_activity.dart';

class JobTimelineWidget extends StatelessWidget {
  const JobTimelineWidget({super.key, required this.activities});

  final List<JobActivity> activities;

  IconData _iconFor(String type) {
    switch (type) {
      case 'posted':
        return Icons.post_add_rounded;
      case 'application_received':
        return Icons.person_add_alt_1_rounded;
      case 'worker_hired':
        return Icons.handshake_rounded;
      case 'started':
        return Icons.play_circle_outline_rounded;
      case 'completion_submitted':
        return Icons.photo_camera_outlined;
      case 'completed':
        return Icons.check_circle_outline_rounded;
      case 'payment_held':
      case 'payment_released':
        return Icons.account_balance_wallet_outlined;
      case 'dispute_opened':
        return Icons.gavel_rounded;
      case 'reviewed':
        return Icons.star_outline_rounded;
      case 'cancelled':
        return Icons.cancel_outlined;
      default:
        return Icons.circle_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    if (activities.isEmpty) {
      return Text(l10n.noTimelineYet, style: Theme.of(context).textTheme.bodyMedium);
    }

    return Column(
      children: [
        for (var i = 0; i < activities.length; i++)
          _TimelineRow(
            icon: _iconFor(activities[i].eventType),
            title: activities[i].message,
            subtitle:
                '${activities[i].actorName} · ${DateFormat('MMM d, HH:mm').format(activities[i].createdAt)}',
            isLast: i == activities.length - 1,
          ),
      ],
    );
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.isLast,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Column(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: const BoxDecoration(
                  color: AppColors.primaryLight,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, size: 18, color: AppColors.primary),
              ),
              if (!isLast)
                Expanded(
                  child: Container(width: 2, color: AppColors.border),
                ),
            ],
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Padding(
              padding: EdgeInsets.only(bottom: isLast ? 0 : AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

String paymentStatusLabel(String status, AppLocalizations l10n) {
  switch (status) {
    case 'held':
      return l10n.paymentHeld;
    case 'released':
      return l10n.paymentReleased;
    case 'disputed':
      return l10n.paymentDisputed;
    default:
      return l10n.paymentUnpaid;
  }
}

Color paymentStatusColor(String status) {
  switch (status) {
    case 'held':
      return AppColors.accent;
    case 'released':
      return AppColors.primary;
    case 'disputed':
      return AppColors.error;
    default:
      return AppColors.textSecondary;
  }
}
