import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/welcome_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/auth/screens/signup_screen.dart';
import '../../features/dashboard/screens/dashboard_screen.dart';
import '../../features/onboarding/screens/business_setup_screen.dart';
import '../../features/onboarding/screens/business_profile_screen.dart';
import '../../features/onboarding/screens/branding_screen.dart';
import '../../features/onboarding/screens/preferences_screen.dart';
import '../../features/onboarding/screens/review_screen.dart';
import '../../features/onboarding/screens/onboarding_complete_screen.dart';
import '../../features/chat/screens/mia_chat_screen.dart';
import '../../features/products/screens/products_list_screen.dart';
import '../../features/products/screens/product_family_form_screen.dart';
import '../../features/products/screens/product_sku_form_screen.dart';
import '../../features/staff_management/screens/staff_form_screen.dart';
import '../../features/retailers/screens/retailers_list_screen.dart';
import '../../features/retailers/screens/retailer_form_screen.dart';
import '../../features/dashboard/screens/module_hub_screen.dart';
import '../../features/retailers/models/retailer_models.dart';
import '../../features/products/models/product_models.dart';
import '../../features/staff_management/models/staff_model.dart';
import '../../features/retailers/screens/retailer_details_screen.dart';
import '../../features/daily_supply_planning/screens/planning_batch_detail_screen.dart';
import '../../features/daily_supply_planning/screens/planning_batch_list_screen.dart';
import '../../features/recommendations/screens/recommendations_screen.dart';
import '../../features/delivery/screens/assignment_list_screen.dart';

class AppRouter {
  AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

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
  static const String moduleHub = '/module-hub';
  static const String retailerForm = '/retailer-form';
  static const String productFamilyForm = '/product-family-form';
  static const String productSkuForm = '/product-sku-form';
  static const String products = '/products';
  static const String retailers = '/retailers';
  static const String recommendations = '/recommendations';
  static const String planning = '/planning';
  static const String assignments = '/assignments';

  static final GoRouter router = GoRouter(
    initialLocation: splash,
    navigatorKey: navigatorKey,
    routes: [
      GoRoute(path: splash, builder: (_, __) => const SplashScreen()),
      GoRoute(path: welcome, builder: (_, __) => const WelcomeScreen()),
      GoRoute(path: login, builder: (_, __) => const LoginScreen()),
      GoRoute(path: signup, builder: (_, __) => const SignupScreen()),
      GoRoute(
        path: actionCenter,
        builder: (_, __) => const DashboardScreen(),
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
      GoRoute(
        path: '/module-hub',
        builder: (context, state) {
          final title = state.uri.queryParameters['title'] ?? 'Module';
          final isStub = state.uri.queryParameters['isStub'] == 'true';
          return ModuleHubScreen(title: title, isStub: isStub);
        },
      ),
      GoRoute(
        path: retailerForm,
        builder: (_, state) => RetailerFormScreen(retailer: state.extra as Retailer?),
      ),
      GoRoute(
        path: productFamilyForm,
        builder: (_, state) => ProductFamilyFormScreen(family: state.extra as ProductFamily?),
      ),
      GoRoute(
        path: productSkuForm,
        builder: (_, state) => ProductSKUFormScreen(sku: state.extra as ProductSKU?),
      ),
      GoRoute(path: dashboard, builder: (_, __) => const MiaChatScreen()),
      GoRoute(path: miaChat, builder: (_, __) => const MiaChatScreen()),
      GoRoute(path: products, builder: (_, __) => const ProductsListScreen()),
      GoRoute(path: retailers, builder: (_, __) => const RetailersListScreen()),
      GoRoute(
        path: '/retailers/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          return RetailerDetailsScreen(retailerId: id);
        },
      ),
      GoRoute(
        path: '/planning/:id',
        builder: (context, state) {
          final id = state.pathParameters['id']!;
          final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '') ?? 0;
          return PlanningBatchDetailScreen(batchId: id, initialTab: tab);
        },
      ),
      GoRoute(
        path: '/staff-form',
        builder: (context, state) {
          final staff = state.extra as StaffModel?;
          return StaffFormScreen(staff: staff);
        },
      ),
      GoRoute(
        path: recommendations,
        builder: (_, __) => const RecommendationsScreen(),
      ),
      GoRoute(
        path: planning,
        builder: (_, __) => const PlanningBatchListScreen(),
      ),
      GoRoute(
        path: assignments,
        builder: (_, __) => const AssignmentListScreen(),
      ),
    ],
    errorBuilder: (_, __) => const Scaffold(
      body: Center(child: Text('Page not found')),
    ),
  );
}
