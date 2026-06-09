import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../models/worker_profile.dart';
import '../../models/job.dart';
import '../../models/user.dart';
import '../../providers/app_providers.dart';
import '../../features/onboarding/splash_screen.dart';
import '../../features/onboarding/onboarding_screen.dart';
import '../../features/auth/login_screen.dart';
import '../../features/auth/register_screen.dart';
import '../../features/auth/verify_email_screen.dart';
import '../../features/client/client_home_screen.dart';
import '../../features/client/nearby_workers_screen.dart';
import '../../features/client/worker_detail_screen.dart';
import '../../features/client/post_job_screen.dart';
import '../../features/client/client_job_detail_screen.dart';
import '../../features/client/explore_screen.dart';
import '../../features/client/chat_screen.dart';
import '../../features/client/notifications_screen.dart';
import '../../features/worker/worker_explore_screen.dart';
import '../../features/worker/worker_screens.dart';
import '../../features/shared/edit_profile_screen.dart';
import '../../features/shared/disputes_screen.dart';
import '../../features/shared/my_reviews_screen.dart';
import '../../features/auth/forgot_password_screen.dart';
import '../../features/auth/reset_password_screen.dart';
import '../../features/shared/id_verification_screen.dart';
import '../../features/shared/phone_verification_screen.dart';
import '../../features/shared/profile_shell.dart';
import '../../features/admin/admin_dashboard_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    refreshListenable: _AuthRefreshListenable(ref),
    redirect: (context, state) {
      final authState = ref.read(authProvider);
      final status = authState.status;
      final path = state.uri.path;
      final pendingEmail = authState.pendingEmail;

      final isPublicRoute = path == '/' ||
          path == '/onboarding' ||
          path == '/login' ||
          path == '/register' ||
          path == '/verify-email' ||
          path == '/forgot-password' ||
          path == '/reset-password';

      if (status == AuthStatus.unknown) return null;

      // After register — always show verify screen until email is confirmed
      if (status == AuthStatus.unauthenticated &&
          pendingEmail != null &&
          pendingEmail.isNotEmpty &&
          path != '/verify-email') {
        return '/verify-email?email=${Uri.encodeComponent(pendingEmail)}';
      }

      if (status == AuthStatus.unauthenticated && !isPublicRoute) {
        return '/login';
      }

      if (status == AuthStatus.authenticated && isPublicRoute) {
        final user = authState.user;
        final home =
            user?.isWorker == true ? '/worker/home' : '/client/home';
        if (path == '/' ||
            path == '/onboarding' ||
            path == '/login' ||
            path == '/register' ||
            path == '/verify-email') {
          return home;
        }
      }

      if (status == AuthStatus.authenticated) {
        final user = authState.user;
        if (user != null &&
            !user.hasProfilePhoto &&
            path != '/edit-profile') {
          return '/edit-profile?required=1';
        }
      }

      if (path.startsWith('/admin') &&
          status == AuthStatus.authenticated &&
          authState.user?.isStaff != true) {
        return authState.user?.isWorker == true
            ? '/worker/home'
            : '/client/home';
      }

      return null;
    },
    routes: [
      GoRoute(path: '/', builder: (_, __) => const SplashScreen()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingScreen()),
      GoRoute(path: '/login', builder: (_, __) => const LoginScreen()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterScreen()),
      GoRoute(path: '/verify-email', builder: (_, __) => const VerifyEmailScreen()),
      GoRoute(path: '/forgot-password', builder: (_, __) => const ForgotPasswordScreen()),
      GoRoute(path: '/reset-password', builder: (_, __) => const ResetPasswordScreen()),
      ShellRoute(
        builder: (_, state, child) => ClientShell(child: child),
        routes: [
          GoRoute(
            path: '/client/home',
            builder: (_, __) => const ClientHomeScreen(),
          ),
          GoRoute(
            path: '/client/jobs',
            builder: (_, __) => const MyJobsScreen(),
          ),
          GoRoute(
            path: '/client/chat',
            builder: (_, __) => const ChatListScreen(),
          ),
          GoRoute(
            path: '/client/explore',
            builder: (_, __) => const ClientExploreScreen(),
          ),
          GoRoute(
            path: '/client/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/client/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/client/chat/:id',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final extra = state.extra;
          return ChatDetailScreen(
            conversationId: id,
            otherUser: extra is UserModel ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/client/workers',
        builder: (_, state) {
          final skill = state.uri.queryParameters['skill'] ?? '';
          return NearbyWorkersScreen(skill: skill);
        },
      ),
      GoRoute(
        path: '/client/worker/:id',
        builder: (_, state) {
          final worker = state.extra as WorkerProfile;
          return WorkerDetailScreen(worker: worker);
        },
      ),
      GoRoute(
        path: '/client/post-job',
        builder: (_, __) => const PostJobScreen(),
      ),
      GoRoute(
        path: '/client/job/:id',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final extra = state.extra;
          return ClientJobDetailScreen(
            jobId: id,
            initialJob: extra is Job ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/edit-profile',
        builder: (_, state) => EditProfileScreen(
          photoRequired: state.uri.queryParameters['required'] == '1',
        ),
      ),
      GoRoute(
        path: '/disputes',
        builder: (_, __) => const DisputesScreen(),
      ),
      GoRoute(
        path: '/my-reviews',
        builder: (_, __) => const MyReviewsScreen(),
      ),
      GoRoute(
        path: '/verify-phone',
        builder: (_, __) => const PhoneVerificationScreen(),
      ),
      GoRoute(
        path: '/verify-id',
        builder: (_, __) => const IdVerificationScreen(),
      ),
      GoRoute(
        path: '/admin',
        builder: (_, __) => const AdminDashboardScreen(),
      ),
      ShellRoute(
        builder: (_, state, child) => WorkerShell(child: child),
        routes: [
          GoRoute(
            path: '/worker/home',
            builder: (_, __) => const WorkerHomeScreen(),
          ),
          GoRoute(
            path: '/worker/applications',
            builder: (_, __) => const MyApplicationsScreen(),
          ),
          GoRoute(
            path: '/worker/chat',
            builder: (_, __) => const ChatListScreen(),
          ),
          GoRoute(
            path: '/worker/jobs',
            builder: (_, __) => const WorkerExploreScreen(),
          ),
          GoRoute(
            path: '/worker/profile',
            builder: (_, __) => const ProfileScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/worker/notifications',
        builder: (_, __) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/worker/chat/:id',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final extra = state.extra;
          return ChatDetailScreen(
            conversationId: id,
            otherUser: extra is UserModel ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/worker/job/:id',
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          final extra = state.extra;
          return WorkerJobDetailScreen(
            jobId: id,
            initialJob: extra is Job ? extra : null,
          );
        },
      ),
      GoRoute(
        path: '/worker/setup',
        builder: (_, __) => const WorkerProfileSetupScreen(),
      ),
    ],
  );
});

class _AuthRefreshListenable extends ChangeNotifier {
  _AuthRefreshListenable(this.ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }

  final Ref ref;
}
