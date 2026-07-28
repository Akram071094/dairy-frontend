import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/onboarding/screens/action_center_screen.dart';
import '../../features/onboarding/screens/business_setup_screen.dart';
import '../../features/onboarding/screens/business_profile_screen.dart';
import '../../features/onboarding/screens/branding_screen.dart';
import '../../features/onboarding/screens/preferences_screen.dart';
import '../../features/onboarding/screens/review_screen.dart';
import '../../features/onboarding/screens/onboarding_complete_screen.dart';
import '../../features/onboarding/screens/module_screen.dart';
import '../../features/chat/screens/mia_chat_screen.dart';
import '../../features/products/screens/product_dashboard_screen.dart';
import '../../features/retailers/screens/retailers_list_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/staff_management/screens/staff_screen.dart';

import '../../features/dashboard/screens/zheng_dashboard_screen.dart';
import '../../features/dashboard/screens/mia_module_overview_screen.dart';

class AppRouter {
  AppRouter._();

  static const String splash = '/';
  static const String welcome = '/welcome';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String actionCenter = '/action-center';
  static const String businessSetup = '/business-setup';
  static const String businessProfile = '/business-profile';
  static const String branding = '/branding';
  static const String preferences = '/preferences';
  static const String review = '/review';
  static const String onboardingComplete = '/complete';
  static const String dashboard = '/app';
  static const String miaChat = '/mia';
  static const String products = '/products';
  static const String retailers = '/retailers';
  static const String dashView = '/dashboard';
  static const String staff = '/staff';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    routes: [
      GoRoute(path: splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: welcome, builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: signup, builder: (_, __) => const SignupScreen()),
      GoRoute(
        path: actionCenter,
        builder: (_, __) => const ActionCenterScreen(),
        routes: [
          GoRoute(
            path: 'business-setup',
            builder: (_, state) => const BusinessSetupScreen(),
          ),
          GoRoute(
            path: 'business-profile',
            builder: (_, state) => const BusinessProfileScreen(),
          ),
          GoRoute(
            path: 'branding',
            builder: (_, state) => const BrandingScreen(),
          ),
          GoRoute(
            path: 'preferences',
            builder: (_, state) => const PreferencesScreen(),
          ),
          GoRoute(
            path: 'review',
            builder: (_, state) => const ReviewScreen(),
          ),
          GoRoute(
            path: 'complete',
            builder: (_, state) => const OnboardingCompleteScreen(),
          ),
        ],
      ),
      GoRoute(path: dashboard, builder: (_, __) => const ZhengDashboardScreen()),
      GoRoute(path: miaChat, builder: (_, __) => const MiaChatScreen()),
      GoRoute(path: products, builder: (_, __) => const ProductDashboardScreen()),
      GoRoute(path: retailers, builder: (_, __) => const RetailersListScreen()),
      GoRoute(path: dashView, builder: (_, __) => const ZhengDashboardScreen()),
      GoRoute(path: staff, builder: (_, __) => const StaffScreen()),
      GoRoute(
        path: '/overview/:module',
        builder: (_, state) {
          final module = state.pathParameters['module'] ?? '';
          return MiaModuleOverviewScreen(moduleName: Uri.decodeComponent(module));
        },
      ),
      GoRoute(
        path: '/module/:name/:sub',
        builder: (_, state) {
          final name = state.pathParameters['name'] ?? '';
          final sub = state.pathParameters['sub'] ?? '';
          return ModuleScreen(moduleName: Uri.decodeComponent(name), subModuleName: Uri.decodeComponent(sub));
        },
      ),
    ],
    errorBuilder: (_, __) => const Scaffold(
      body: Center(child: Text('Page not found')),
    ),
  );
}
