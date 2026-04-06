import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/analytics/presentation/screens/analytics_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/resume/presentation/screens/resume_checker_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../features/auth/presentation/notifiers/auth_notifier.dart';
import '../../features/auth/presentation/screens/splash_screen.dart';
import '../../features/auth/presentation/screens/onboarding_screen.dart';
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/admin_login_screen.dart';
import '../../features/auth/presentation/screens/profile_setup_screen.dart';
import '../../features/dashboard/presentation/screens/home_tab.dart';
import '../../features/dashboard/presentation/widgets/main_nav_shell.dart';
import '../../features/companies/presentation/screens/companies_screen.dart';
import '../../features/companies/presentation/screens/add_company_screen.dart';
import '../../features/companies/presentation/screens/company_detail_screen.dart';
import '../../features/registrations/presentation/screens/my_drives_screen.dart';
import '../../features/registrations/presentation/screens/round_tracker_screen.dart';

class DummyScreen extends StatelessWidget {
  final String title;
  const DummyScreen({super.key, required this.title});
  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(title: Text(title)), body: Center(child: Text(title)));
}

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final GlobalKey<NavigatorState> _shellNavigatorKey =
    GlobalKey<NavigatorState>(debugLabel: 'shell');

final routerProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authNotifierProvider);

  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/splash',
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/admin-login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      GoRoute(
        path: '/admin/add-company',
        builder: (context, state) => const AddCompanyScreen(),
      ),
      GoRoute(
        path: '/profile-setup',
        builder: (context, state) => const ProfileSetupScreen(),
      ),
      ShellRoute(
        navigatorKey: _shellNavigatorKey,
        builder: (context, state, child) {
          return MainNavShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/dashboard/home',
            builder: (context, state) => const HomeTab(),
          ),
          GoRoute(
            path: '/dashboard/companies',
            builder: (context, state) => const CompaniesScreen(),
          ),
          GoRoute(
            path: '/dashboard/my-drives',
            builder: (context, state) => const MyDrivesScreen(),
          ),
          GoRoute(
            path: '/dashboard/analytics',
            builder: (context, state) => const AnalyticsScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/company/:companyId',
        builder: (context, state) =>
            CompanyDetailScreen(companyId: state.pathParameters['companyId']!),
      ),
      GoRoute(
        path: '/registration/:regId/track',
        builder: (context, state) =>
            RoundTrackerScreen(regId: state.pathParameters['regId']!),
      ),
      GoRoute(
        path: '/resume-checker',
        builder: (context, state) => const ResumeCheckerScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
    ],
    redirect: (context, state) async {
      final isSplash = state.uri.toString() == '/splash';
      final isLogin = state.uri.toString() == '/login';
      final isOnboarding = state.uri.toString() == '/onboarding';

      // Ensure Box is opened immediately (this takes a microsecond after initialization in main)
      final box = Hive.isBoxOpen('app_settings')
          ? Hive.box('app_settings')
          : await Hive.openBox('app_settings');

      final bool onboardingSeen =
          box.get('onboarding_seen', defaultValue: false);

      // If Auth is still computing, hold in splash (or current state)
      if (authState.isLoading) return null;

      final user = authState.value;
      final isAuthenticated = user != null;

      // Onboarding wall
      if (!onboardingSeen && !isOnboarding && !isSplash) {
        return '/onboarding';
      }

      // Guest logic
      if (!isAuthenticated) {
        if (!isLogin && !isSplash && !isOnboarding) return '/login';
        return null;
      }

      // Authenticated logic
      if (isLogin || isSplash || isOnboarding) {
        if (user.isProfileComplete) return '/dashboard/home';
        return '/profile-setup';
      }

      if (!user.isProfileComplete && state.uri.toString() != '/profile-setup') {
        return '/profile-setup';
      }

      return null; // Let the navigation occur uninterrupted
    },
  );
});
