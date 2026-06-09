import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/config/app_config.dart';
import '../../core/l10n/app_localizations.dart';
import '../../core/theme/app_theme.dart';
import '../../models/job_category.dart';
import '../../providers/app_providers.dart';
import '../shared/notification_bell.dart';
import '../shared/location_map_widget.dart';
import '../widgets/app_components.dart';
import '../widgets/dashboard_widgets.dart';

class ClientHomeScreen extends ConsumerStatefulWidget {
  const ClientHomeScreen({super.key});

  @override
  ConsumerState<ClientHomeScreen> createState() => _ClientHomeScreenState();
}

class _ClientHomeScreenState extends ConsumerState<ClientHomeScreen> {
  List<JobCategory>? _categories;

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await ref.read(jobServiceProvider).getCategories();
      if (mounted) setState(() => _categories = categories);
    } catch (_) {}
  }

  Future<void> _pickAndSaveLocation() async {
    final l10n = AppLocalizations.of(context);
    final user = ref.read(authProvider).user;
    final result = await LocationPickerScreen.open(
      context,
      initialLat: user?.latitude ?? AppConfig.defaultLat,
      initialLon: user?.longitude ?? AppConfig.defaultLon,
      title: l10n.setLocation,
    );
    if (result == null || !mounted) return;
    try {
      await ref.read(authServiceProvider).updateProfile({
        'latitude': result.lat,
        'longitude': result.lon,
      });
      await ref.read(authProvider.notifier).refreshProfile();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.locationSaved)),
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final user = ref.watch(authProvider).user;
    final grid = _categories?.take(8).toList() ?? [];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _loadCategories,
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            ClientHomeHero(
              greeting: l10n.welcomeClient.split('?').first.trim(),
              name: user?.fullName ?? l10n.appName,
              subtitle: l10n.findWorkers,
              searchHint: l10n.searchServices,
              photoUrl: user?.profilePhoto,
              onSearchTap: () => context.push('/client/explore'),
              locationLabel: user?.district?.trim().isNotEmpty == true
                  ? user!.district!
                  : l10n.setLocation,
              onLocationTap: _pickAndSaveLocation,
              actions: [
                NotificationBellButton(iconColor: Colors.white),
                IconButton(
                  icon: const Icon(Icons.language_rounded, color: Colors.white),
                  onPressed: () => showLanguageSheet(
                    context,
                    () => ref.read(localeProvider.notifier).setLocale(const Locale('en')),
                    () => ref.read(localeProvider.notifier).setLocale(const Locale('rw')),
                    () => ref.read(localeProvider.notifier).setLocale(const Locale('fr')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            PostJobBanner(
              title: l10n.postJob,
              subtitle: l10n.onboardingBody2.split('.').first,
              actionLabel: l10n.getStarted,
              onTap: () => context.push('/client/post-job'),
            ),
            if (grid.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              SectionHeader(
                title: l10n.popularServices,
                subtitle: l10n.tapToBrowse,
                action: TextButton(
                  onPressed: () => context.push('/client/explore'),
                  child: Text(l10n.seeAll),
                ),
              ),
              CategoryHomeGrid(
                categories: grid,
                onTap: (cat) => context.push(
                  '/client/workers?skill=${Uri.encodeComponent(cat.name)}',
                ),
              ),
            ],
            const SizedBox(height: 100),
          ],
        ),
      ),
    );
  }
}
