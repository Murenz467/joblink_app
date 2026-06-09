import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';

/// Opens notifications from the app bar — separate from Chat in the bottom nav.
class NotificationBellButton extends ConsumerWidget {
  const NotificationBellButton({super.key, this.iconColor});

  final Color? iconColor;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isWorker = ref.watch(authProvider).user?.isWorker ?? false;
    final path = isWorker ? '/worker/notifications' : '/client/notifications';
    final unreadAsync = ref.watch(unreadNotificationCountProvider);
    final icon = Icon(Icons.notifications_outlined, color: iconColor);

    return unreadAsync.when(
      data: (count) => Badge(
        isLabelVisible: count > 0,
        label: Text(count > 9 ? '9+' : '$count'),
        backgroundColor: AppColors.error,
        child: IconButton(
          icon: icon,
          onPressed: () async {
            await context.push(path);
            ref.invalidate(unreadNotificationCountProvider);
          },
        ),
      ),
      loading: () => IconButton(
        icon: icon,
        onPressed: () => context.push(path),
      ),
      error: (_, __) => IconButton(
        icon: icon,
        onPressed: () => context.push(path),
      ),
    );
  }
}
