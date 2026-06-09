import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../providers/app_providers.dart';
import '../shared/notification_bell.dart';
import '../widgets/app_components.dart';
import '../widgets/user_avatar.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authProvider).user;
    final locale = ref.watch(localeProvider);
    final isWorker = user?.isWorker ?? false;
    final notifPath =
        isWorker ? '/worker/notifications' : '/client/notifications';

    return Scaffold(
      appBar: AppPageHeader(
        title: l10n.settings,
        actions: [NotificationBellButton()],
      ),
      body: user == null
          ? const Center(
              child: CircularProgressIndicator(color: AppColors.primary),
            )
          : ListView(
              padding: const EdgeInsets.all(AppSpacing.lg),
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  decoration: BoxDecoration(
                    gradient: AppColors.headerGradient,
                    borderRadius: BorderRadius.circular(AppRadius.xl),
                    boxShadow: AppShadows.soft,
                  ),
                  child: Column(
                    children: [
                      UserAvatar(
                        name: user.fullName,
                        photoUrl: user.profilePhoto,
                        radius: 40,
                        fontSize: 32,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        user.fullName,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: Colors.white,
                            ),
                      ),
                      Text(
                        user.email,
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.85),
                        ),
                      ),
                      if (user.phoneNumber.isNotEmpty)
                        Text(
                          user.phoneNumber,
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.75),
                          ),
                        ),
                      const SizedBox(height: AppSpacing.sm),
                      StatusChip(
                        label: user.role.toUpperCase(),
                        color: Colors.white,
                        background: Colors.white.withValues(alpha: 0.18),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SectionLabel(title: l10n.account),
                _SettingsTile(
                  icon: Icons.star_outline_rounded,
                  title: l10n.myReviews,
                  subtitle: l10n.reviewsReceived,
                  onTap: () => context.push('/my-reviews'),
                ),
                if (isWorker) ...[
                  _SettingsTile(
                    icon: Icons.phone_android_outlined,
                    title: l10n.phoneVerification,
                    subtitle: l10n.verifyPhoneHint,
                    onTap: () => context.push('/verify-phone'),
                  ),
                  _SettingsTile(
                    icon: Icons.verified_user_outlined,
                    title: l10n.verifyId,
                    subtitle: l10n.getVerified,
                    onTap: () => context.push('/verify-id'),
                  ),
                ],
                _SettingsTile(
                  icon: Icons.person_outline_rounded,
                  title: l10n.editProfile,
                  subtitle: l10n.updateYourDetails,
                  onTap: () => context.push('/edit-profile'),
                ),
                _SettingsTile(
                  icon: Icons.notifications_outlined,
                  title: l10n.notifications,
                  subtitle: l10n.viewAlerts,
                  onTap: () => context.push(notifPath),
                ),
                if (user.isStaff)
                  _SettingsTile(
                    icon: Icons.admin_panel_settings_outlined,
                    title: l10n.adminDashboard,
                    subtitle: l10n.adminDashboardHint,
                    onTap: () => context.push('/admin'),
                  ),
                _SettingsTile(
                  icon: Icons.gavel_rounded,
                  title: l10n.disputesCenter,
                  subtitle: l10n.disputesCenterHint,
                  onTap: () => context.push('/disputes'),
                ),
                if (user.isWorker)
                  _SettingsTile(
                    icon: Icons.badge_outlined,
                    title: l10n.completeProfile,
                    subtitle: l10n.workerProfileHint,
                    onTap: () => context.push('/worker/setup'),
                  ),
                const SizedBox(height: AppSpacing.md),
                _SectionLabel(title: l10n.preferences),
                _SettingsTile(
                  icon: Icons.language_rounded,
                  title: l10n.language,
                  subtitle: locale.languageCode == 'rw'
                      ? l10n.kinyarwanda
                      : locale.languageCode == 'fr'
                          ? l10n.french
                          : l10n.english,
                  onTap: () => showLanguageSheet(
                    context,
                    () => ref
                        .read(localeProvider.notifier)
                        .setLocale(const Locale('en')),
                    () => ref
                        .read(localeProvider.notifier)
                        .setLocale(const Locale('rw')),
                    () => ref
                        .read(localeProvider.notifier)
                        .setLocale(const Locale('fr')),
                  ),
                ),
                const SizedBox(height: AppSpacing.md),
                _SectionLabel(title: l10n.support),
                _SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: l10n.helpCenter,
                  subtitle: l10n.helpCenterHint,
                  onTap: () => _showHelpDialog(context, l10n),
                ),
                _SettingsTile(
                  icon: Icons.info_outline_rounded,
                  title: l10n.aboutApp,
                  subtitle: l10n.aboutAppHint,
                  onTap: () => _showAboutDialog(context, l10n),
                ),
                const SizedBox(height: AppSpacing.lg),
                _SettingsTile(
                  icon: Icons.logout_rounded,
                  title: l10n.logout,
                  destructive: true,
                  onTap: () async {
                    await ref.read(authProvider.notifier).logout();
                    if (context.mounted) context.go('/login');
                  },
                ),
              ],
            ),
    );
  }

  void _showHelpDialog(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.helpCenter),
        content: Text(l10n.helpCenterBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }

  void _showAboutDialog(BuildContext context, AppLocalizations l10n) {
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.aboutApp),
        content: Text(l10n.aboutAppBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(l10n.ok),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(
        left: AppSpacing.xs,
        bottom: AppSpacing.sm,
      ),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelMedium?.copyWith(
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.8,
            ),
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  const _SettingsTile({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final color = destructive ? AppColors.error : AppColors.textPrimary;
    return Container(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.md),
        border: Border.all(color: AppColors.border),
      ),
      clipBehavior: Clip.antiAlias,
      child: Material(
        color: AppColors.surface,
        child: ListTile(
          leading: Icon(
            icon,
            color: destructive ? AppColors.error : AppColors.primary,
          ),
          title: Text(
            title,
            style: TextStyle(fontWeight: FontWeight.w600, color: color),
          ),
          subtitle: subtitle != null ? Text(subtitle!) : null,
          trailing: Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
          onTap: onTap,
        ),
      ),
    );
  }
}

class ClientShell extends StatelessWidget {
  const ClientShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: PremiumBottomNav(
        selectedIndex: _indexFromLocation(context),
        onDestinationSelected: (i) => _go(context, i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.work_outline_rounded),
            selectedIcon: const Icon(Icons.work_rounded),
            label: l10n.myJobs,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: l10n.chat,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  int _indexFromLocation(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    if (loc.startsWith('/client/jobs')) return 1;
    if (loc.startsWith('/client/chat')) return 2;
    if (loc.startsWith('/client/profile')) return 3;
    // Browse services (from home) — keep Home tab selected
    if (loc.startsWith('/client/explore')) return 0;
    return 0;
  }

  void _go(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/client/home');
      case 1:
        context.go('/client/jobs');
      case 2:
        context.go('/client/chat');
      case 3:
        context.go('/client/profile');
    }
  }
}

class WorkerShell extends StatelessWidget {
  const WorkerShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      body: child,
      bottomNavigationBar: PremiumBottomNav(
        selectedIndex: _indexFromLocation(context),
        onDestinationSelected: (i) => _go(context, i),
        destinations: [
          NavigationDestination(
            icon: const Icon(Icons.home_outlined),
            selectedIcon: const Icon(Icons.home_rounded),
            label: l10n.home,
          ),
          NavigationDestination(
            icon: const Icon(Icons.assignment_outlined),
            selectedIcon: const Icon(Icons.assignment_rounded),
            label: l10n.myApplications,
          ),
          NavigationDestination(
            icon: const Icon(Icons.chat_bubble_outline_rounded),
            selectedIcon: const Icon(Icons.chat_bubble_rounded),
            label: l10n.chat,
          ),
          NavigationDestination(
            icon: const Icon(Icons.person_outline_rounded),
            selectedIcon: const Icon(Icons.person_rounded),
            label: l10n.profile,
          ),
        ],
      ),
    );
  }

  int _indexFromLocation(BuildContext context) {
    final loc = GoRouterState.of(context).uri.path;
    if (loc.startsWith('/worker/applications')) return 1;
    if (loc.startsWith('/worker/chat')) return 2;
    if (loc.startsWith('/worker/profile')) return 3;
    // Browse jobs (from home) — keep Home tab selected
    if (loc.startsWith('/worker/jobs')) return 0;
    return 0;
  }

  void _go(BuildContext context, int index) {
    switch (index) {
      case 0:
        context.go('/worker/home');
      case 1:
        context.go('/worker/applications');
      case 2:
        context.go('/worker/chat');
      case 3:
        context.go('/worker/profile');
    }
  }
}
