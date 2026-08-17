import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'core/network/api_client.dart';
import 'core/network/api_interceptors.dart';
import 'core/router/app_router.dart';
import 'features/auth/providers/auth_provider.dart';
import 'features/auth/services/auth_service.dart';
import 'features/onboarding/providers/onboarding_provider.dart';
import 'features/dashboard/providers/dashboard_provider.dart';
import 'features/staff_management/providers/staff_provider.dart';
import 'features/staff_management/services/staff_service.dart';
import 'features/retailers/providers/retailer_provider.dart';
import 'features/retailers/services/retailer_service.dart';
import 'features/products/providers/product_provider.dart';
import 'features/products/services/product_service.dart';
import 'features/supply_config/providers/supply_config_provider.dart';
import 'features/supply_config/services/supply_config_service.dart';
import 'features/daily_supply_planning/providers/daily_supply_planning_provider.dart';
import 'features/daily_supply_planning/services/planning_service.dart';
import 'features/recommendations/providers/recommendation_provider.dart';
import 'features/recommendations/services/recommendation_service.dart';
import 'features/collections/providers/collection_provider.dart';
import 'features/collections/services/collection_service.dart';
import 'core/constants/api_constants.dart';
import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final storage = FlutterSecureStorage();
  final apiClient = ApiClient(storage: storage);
  final dairyAiClient = ApiClient(storage: storage, baseUrl: ApiConstants.dairyAiBaseUrl);

  AuthInterceptor.onSessionExpired = () {
    storage.delete(key: AppConstants.accessTokenKey);
    storage.delete(key: AppConstants.refreshTokenKey);
    storage.delete(key: AppConstants.currentOrgIdKey);
    AppRouter.router.go(AppRouter.login);
  };

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AuthProvider(
            authService: AuthService(apiClient: apiClient),
            storage: storage,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => OnboardingProvider(apiClient),
        ),
        ChangeNotifierProvider(
          create: (_) => DashboardProvider(apiClient: apiClient),
        ),
        ChangeNotifierProvider(
          create: (_) => StaffProvider(
            staffService: StaffService(apiClient: apiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RetailerProvider(
            retailerService: RetailerService(apiClient: apiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => ProductProvider(
            productService: ProductService(apiClient: apiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => SupplyConfigProvider(
            supplyConfigService: SupplyConfigService(apiClient: apiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => DailySupplyPlanningProvider(
            service: PlanningService(apiClient: apiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => RecommendationProvider(
            service: RecommendationService(apiClient: dairyAiClient),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => CollectionProvider(
            service: CollectionService(apiClient: apiClient),
          ),
        ),
      ],
      child: const DairyApp(),
    ),
  );
}

class DairyApp extends StatelessWidget {
  const DairyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.lightTheme,
      routerConfig: AppRouter.router,
      debugShowCheckedModeBanner: false,
    );
  }
}
