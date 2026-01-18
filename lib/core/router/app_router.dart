/// KisanForge AI - Router Configuration
/// GoRouter setup with nested navigation

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../constants/app_constants.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/crop_doctor/presentation/screens/crop_doctor_screen.dart';
import '../../features/crop_doctor/presentation/screens/diagnosis_result_screen.dart';
import '../../features/market/presentation/screens/market_screen.dart';
import '../../features/advisor/presentation/screens/advisor_screen.dart';
import '../../features/finance/presentation/screens/finance_screen.dart';
import '../../features/notifications/presentation/screens/notifications_screen.dart';
import '../../features/profile/presentation/screens/profile_screen.dart';
import '../../features/onboarding/presentation/screens/onboarding_screen.dart';
import '../../features/chat/presentation/screens/ai_chat_screen.dart';
import '../../shared/widgets/app_shell.dart';

// New Feature Imports
import '../../features/community/presentation/screens/community_screen.dart';
import '../../features/community/presentation/screens/post_detail_screen.dart';
import '../../features/community/presentation/screens/create_post_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';
import '../../features/weather/presentation/screens/weather_screen.dart';
import '../../features/calendar/presentation/screens/calendar_screen.dart';
import '../../features/inventory/presentation/screens/inventory_screen.dart';
import '../../features/knowledge/presentation/screens/knowledge_screen.dart';
import '../../features/gamification/presentation/screens/achievements_screen.dart';

// Auth Feature Imports
import '../../features/auth/presentation/screens/login_screen.dart';
import '../../features/auth/presentation/screens/signup_screen.dart';
import '../../features/auth/presentation/screens/forgot_password_screen.dart';

/// Global navigator keys - must be static to avoid recreation
final _rootNavigatorKey = GlobalKey<NavigatorState>(debugLabel: 'root');
final _dashboardKey = GlobalKey<NavigatorState>(debugLabel: 'dashboard');
final _cropDoctorKey = GlobalKey<NavigatorState>(debugLabel: 'cropDoctor');
final _marketKey = GlobalKey<NavigatorState>(debugLabel: 'market');
final _advisorKey = GlobalKey<NavigatorState>(debugLabel: 'advisor');
final _financeKey = GlobalKey<NavigatorState>(debugLabel: 'finance');

/// Check if user has completed onboarding
bool _hasCompletedOnboarding() {
  final settingsBox = Hive.box('app_settings');
  return settingsBox.get('onboarding_completed', defaultValue: false);
}

/// Mark onboarding as completed
void markOnboardingComplete() {
  final settingsBox = Hive.box('app_settings');
  settingsBox.put('onboarding_completed', true);
}

/// Check if user is authenticated via Firebase
bool _isUserAuthenticated() {
  try {
    // Import at top: import 'package:firebase_auth/firebase_auth.dart';
    final user = FirebaseAuth.instance.currentUser;
    return user != null;
  } catch (e) {
    return false;
  }
}

/// Router provider for Riverpod
final routerProvider = Provider<GoRouter>((ref) {
  return AppRouter.router;
});

/// Application Router
class AppRouter {
  static final router = GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/dashboard',
    debugLogDiagnostics: true,
    redirect: (context, state) {
      // Check states
      final hasOnboarded = _hasCompletedOnboarding();
      final isAuthenticated = _isUserAuthenticated();
      
      // Route checks
      final isOnboardingRoute = state.matchedLocation == '/onboarding';
      final isAuthRoute = state.matchedLocation.startsWith('/auth');

      // Step 1: If not onboarded, go to onboarding
      if (!hasOnboarded && !isOnboardingRoute) {
        return '/onboarding';
      }

      // Step 2: If onboarded but on onboarding page, go to dashboard or login
      if (hasOnboarded && isOnboardingRoute) {
        return isAuthenticated ? '/dashboard' : '/auth/login';
      }

      // Step 3: If onboarded but not authenticated, redirect to login
      // (Skip this if already on auth route)
      if (hasOnboarded && !isAuthenticated && !isAuthRoute && !isOnboardingRoute) {
        return '/auth/login';
      }

      // Step 4: If authenticated and on auth route, go to dashboard
      if (isAuthenticated && isAuthRoute) {
        return '/dashboard';
      }

      return null; // No redirect
    },
    routes: [
      // Main App Shell with Bottom Navigation
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return AppShell(navigationShell: navigationShell);
        },
        branches: [
          // Dashboard Branch
          StatefulShellBranch(
            navigatorKey: _dashboardKey,
            routes: [
              GoRoute(
                path: '/dashboard',
                name: AppConstants.routeDashboard,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const DashboardScreen(),
                ),
              ),
            ],
          ),

          // Crop Doctor Branch
          StatefulShellBranch(
            navigatorKey: _cropDoctorKey,
            routes: [
              GoRoute(
                path: '/crop-doctor',
                name: AppConstants.routeCropDoctor,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const CropDoctorScreen(),
                ),
                routes: [
                  GoRoute(
                    path: 'result/:diagnosisId',
                    name: AppConstants.routeCropDoctorResult,
                    builder: (context, state) {
                      final diagnosisId =
                          state.pathParameters['diagnosisId'] ?? '';
                      return DiagnosisResultScreen(diagnosisId: diagnosisId);
                    },
                  ),
                ],
              ),
            ],
          ),

          // Market Branch
          StatefulShellBranch(
            navigatorKey: _marketKey,
            routes: [
              GoRoute(
                path: '/market',
                name: AppConstants.routeMarket,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const MarketScreen(),
                ),
              ),
            ],
          ),

          // Advisor Branch
          StatefulShellBranch(
            navigatorKey: _advisorKey,
            routes: [
              GoRoute(
                path: '/advisor',
                name: AppConstants.routeAdvisor,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const AdvisorScreen(),
                ),
              ),
            ],
          ),

          // Finance Branch
          StatefulShellBranch(
            navigatorKey: _financeKey,
            routes: [
              GoRoute(
                path: '/finance',
                name: AppConstants.routeFinance,
                pageBuilder: (context, state) => NoTransitionPage(
                  key: state.pageKey,
                  child: const FinanceScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      // Non-shell routes (full screen)
      GoRoute(
        path: '/notifications',
        name: 'notifications',
        builder: (context, state) => const NotificationsScreen(),
      ),
      GoRoute(
        path: '/profile',
        name: 'profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        name: 'onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      GoRoute(
        path: '/chat',
        name: 'ai-chat',
        builder: (context, state) => const AIChatScreen(),
      ),

      // New Feature Routes
      GoRoute(
        path: '/community',
        name: AppConstants.routeCommunity,
        builder: (context, state) => const CommunityScreen(),
        routes: [
          GoRoute(
            path: 'create',
            name: AppConstants.routeCommunityCreate,
            builder: (context, state) => const CreatePostScreen(),
          ),
          GoRoute(
            path: ':postId',
            name: AppConstants.routeCommunityPost,
            builder: (context, state) {
              final postId = state.pathParameters['postId'] ?? '';
              return PostDetailScreen(postId: postId);
            },
          ),
        ],
      ),
      GoRoute(
        path: '/settings',
        name: AppConstants.routeSettings,
        builder: (context, state) => const SettingsScreen(),
      ),
      GoRoute(
        path: '/weather',
        name: AppConstants.routeWeather,
        builder: (context, state) => const WeatherScreen(),
      ),
      GoRoute(
        path: '/calendar',
        name: AppConstants.routeCalendar,
        builder: (context, state) => const CalendarScreen(),
      ),
      GoRoute(
        path: '/inventory',
        name: AppConstants.routeInventory,
        builder: (context, state) => const InventoryScreen(),
      ),
      GoRoute(
        path: '/knowledge',
        name: AppConstants.routeKnowledge,
        builder: (context, state) => const KnowledgeScreen(),
      ),
      GoRoute(
        path: '/achievements',
        name: AppConstants.routeAchievements,
        builder: (context, state) => const AchievementsScreen(),
      ),

      // Auth Routes
      GoRoute(
        path: '/auth/login',
        name: 'login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/auth/signup',
        name: 'signup',
        builder: (context, state) => const SignUpScreen(),
      ),
      GoRoute(
        path: '/auth/forgot-password',
        name: 'forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
    ],
    errorBuilder: (context, state) => Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.red),
            const SizedBox(height: 16),
            Text(
              'Page not found',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            Text(
              state.uri.toString(),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => context.go('/dashboard'),
              child: const Text('Go to Dashboard'),
            ),
          ],
        ),
      ),
    ),
  );
}
