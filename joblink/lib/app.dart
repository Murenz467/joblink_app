import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/l10n/app_localizations.dart';
import 'core/l10n/fallback_localizations.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'firebase_bootstrap.dart';
import 'providers/app_providers.dart';

final rootScaffoldMessengerKey = GlobalKey<ScaffoldMessengerState>();

class JobLinkApp extends ConsumerStatefulWidget {
  const JobLinkApp({super.key});

  @override
  ConsumerState<JobLinkApp> createState() => _JobLinkAppState();
}

class _JobLinkAppState extends ConsumerState<JobLinkApp> {
  @override
  void initState() {
    super.initState();
    ref.read(notificationServiceProvider).onForegroundMessage = _onPush;
  }

  void _onPush(RemoteMessage message) {
    ref.invalidate(unreadNotificationCountProvider);
    final title = message.notification?.title;
    if (title == null || title.isEmpty) return;
    rootScaffoldMessengerKey.currentState?.showSnackBar(
      SnackBar(content: Text(title)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);
    final locale = ref.watch(localeProvider);

    return MaterialApp.router(
      title: 'JobLink',
      debugShowCheckedModeBanner: false,
      scaffoldMessengerKey: rootScaffoldMessengerKey,
      theme: buildAppTheme(),
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        FallbackMaterialLocalizationsDelegate(),
        FallbackWidgetsLocalizationsDelegate(),
        FallbackCupertinoLocalizationsDelegate(),
      ],
      routerConfig: router,
    );
  }
}

Future<void> bootstrap() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initFirebase();
  runApp(const ProviderScope(child: JobLinkApp()));
}
