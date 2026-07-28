import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/router/app_router.dart';
import 'package:dairy_frontend/core/theme/zheng_theme.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';

class ZhengDashboardScreen extends StatefulWidget {
  const ZhengDashboardScreen({super.key});

  @override
  State<ZhengDashboardScreen> createState() => _ZhengDashboardScreenState();
}

class _ZhengDashboardScreenState extends State<ZhengDashboardScreen> {
  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final user = authProvider.currentUser;
    final userName = (user?.firstName?.isNotEmpty == true)
        ? user!.firstName!
        : (user?.email?.split('@').first ?? 'User');

    return Scaffold(
      backgroundColor: ZhengTheme.bg,
      appBar: AppBar(
        backgroundColor: ZhengTheme.bg,
        elevation: 0,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: ZhengTheme.primary,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 24),
            ),
            const SizedBox(width: 12),
            const Text(
              'Zheng',
              style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          Container(
            margin: const EdgeInsets.only(right: 16),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: ZhengTheme.surface,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(Icons.person_rounded, color: ZhengTheme.primary, size: 16),
                const SizedBox(width: 6),
                Text(
                  userName,
                  style: TextStyle(color: ZhengTheme.primaryLight, fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(width: 3, height: 16, color: ZhengTheme.primary),
                const SizedBox(width: 8),
                Text(
                  'MODULES',
                  style: TextStyle(
                    color: ZhengTheme.textSec,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 1.5,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 1.1,
              children: [
                _buildModuleCard('Dashboard', '2 items', Icons.dashboard_rounded, () => _openModule('Dashboard')),
                _buildModuleCard('Products', '3 items', Icons.category_rounded, () => _openModule('Products')),
                _buildModuleCard('Retailers', '3 items', Icons.store_rounded, () => _openModule('Retailers')),
                _buildModuleCard('Inventory', '3 items', Icons.inventory_2_rounded, () => _openModule('Inventory')),
                _buildModuleCard('Planning & Delivery', '3 items', Icons.route_rounded, () => _openModule('Planning & Delivery')),
                _buildModuleCard('Collections', '3 items', Icons.payments_rounded, () => _openModule('Collections')),
              ],
            ),
            const SizedBox(height: 12),
            _buildFullWidthCard('Staff', '3 items', Icons.people_rounded, () => _openModule('Staff')),
            const SizedBox(height: 32),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: ZhengTheme.cardBorder.withOpacity(0.5))),
          color: ZhengTheme.bg,
        ),
        child: SafeArea(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Zheng v1.0.0', style: TextStyle(color: ZhengTheme.textMuted, fontSize: 12)),
              GestureDetector(
                onTap: () async {
                  await authProvider.logout();
                  if (context.mounted) {
                    context.go(AppRouter.welcome);
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: ZhengTheme.surface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: ZhengTheme.cardBorder),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.logout_rounded, color: ZhengTheme.textSec, size: 16),
                      const SizedBox(width: 6),
                      Text('Logout', style: TextStyle(color: ZhengTheme.textSec, fontSize: 13)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildModuleCard(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: ZhengTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ZhengTheme.cardBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ZhengTheme.primary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: ZhengTheme.primaryLight, size: 28),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: ZhengTheme.text, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: ZhengTheme.primary, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  Widget _buildFullWidthCard(String title, String subtitle, IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 24),
        decoration: BoxDecoration(
          color: ZhengTheme.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: ZhengTheme.cardBorder),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: ZhengTheme.primary.withOpacity(0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: ZhengTheme.primaryLight, size: 28),
            ),
            const SizedBox(height: 16),
            Text(title, style: const TextStyle(color: ZhengTheme.text, fontSize: 15, fontWeight: FontWeight.w600)),
            const SizedBox(height: 4),
            Text(subtitle, style: TextStyle(color: ZhengTheme.primary, fontSize: 12, fontWeight: FontWeight.w500)),
          ],
        ),
      ),
    );
  }

  void _openModule(String moduleName) {
    context.push('/overview/${Uri.encodeComponent(moduleName)}');
  }
}
