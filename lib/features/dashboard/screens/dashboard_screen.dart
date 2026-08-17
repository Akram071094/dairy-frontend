import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userName = authProvider.currentUser?.firstName ?? 'Second';

    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFF2E9E5B),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Icon(Icons.agriculture_rounded, color: Colors.white, size: 24),
                      ),
                      const SizedBox(width: 12),
                      const Text(
                        'Zheng',
                        style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF16251E),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.person, color: Color(0xFF2E9E5B), size: 16),
                        const SizedBox(width: 6),
                        Text(
                          userName.isNotEmpty ? userName : 'Second',
                          style: const TextStyle(color: Color(0xFF2E9E5B), fontWeight: FontWeight.w600, fontSize: 14),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Container(
                          width: 4,
                          height: 16,
                          decoration: BoxDecoration(color: const Color(0xFF5A8066), borderRadius: BorderRadius.circular(2)),
                        ),
                        const SizedBox(width: 8),
                        const Text(
                          'MODULES',
                          style: TextStyle(color: Color(0xFF7A9386), fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    GridView.count(
                      crossAxisCount: 2,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.25,
                      children: [
                        _buildModuleCard(
                          title: 'Dashboard',
                          itemCount: 2,
                          icon: Icons.dashboard_rounded,
                          isStub: true,
                        ),
                        _buildModuleCard(
                          title: 'Products',
                          itemCount: 3,
                          icon: Icons.category_rounded,
                        ),
                        _buildModuleCard(
                          title: 'Retailers',
                          itemCount: 3,
                          icon: Icons.store_rounded,
                        ),
                        _buildModuleCard(
                          title: 'Inventory',
                          itemCount: 3,
                          icon: Icons.inventory_2_rounded,
                          isStub: true,
                        ),
                        _buildModuleCard(
                          title: 'Planning & Delivery',
                          itemCount: 3,
                          icon: Icons.route_rounded,
                          isPlanning: true,
                        ),
                        _buildModuleCard(
                          title: 'Execution',
                          itemCount: 3,
                          icon: Icons.play_circle_outline_rounded,
                          isExecution: true,
                        ),
                        _buildModuleCard(
                          title: 'Collections',
                          itemCount: 3,
                          icon: Icons.payments_rounded,
                          isStub: true,
                        ),
                        _buildModuleCard(
                          title: 'Recommendations',
                          itemCount: 2,
                          icon: Icons.lightbulb_rounded,
                          isRecommendations: true,
                        ),
                      ],
                    ),
                    _buildModuleCard(
                      title: 'Staff',
                      itemCount: 3,
                      icon: Icons.people_rounded,
                      isFullWidth: true,
                    ),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  const Text('Zheng v1.0.0', style: TextStyle(color: Color(0xFF5A6F62), fontSize: 12)),
                  const SizedBox(width: 16),
                  GestureDetector(
                    onTap: () async {
                      await context.read<AuthProvider>().logout();
                      if (context.mounted) context.go('/welcome');
                    },
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1A241F),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: const Color(0xFF2A3A32)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.logout_rounded, color: Color(0xFF5A8066), size: 14),
                          SizedBox(width: 6),
                          Text('Logout', style: TextStyle(color: Color(0xFF5A8066), fontSize: 12)),
                        ],
                      ),
                    ),
                  ),
                  const Spacer(),
                  GestureDetector(
                    onTap: () => context.push('/mia'),
                    child: Container(
                      width: MediaQuery.of(context).size.width * 0.25,
                      padding: const EdgeInsets.symmetric(vertical: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.auto_awesome, color: Colors.white, size: 16),
                          SizedBox(width: 8),
                          Text(
                            'M I A',
                            style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold, letterSpacing: 2),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildModuleCard({
    required String title,
    required int itemCount,
    required IconData icon,
    bool isSelected = false,
    bool isFullWidth = false,
    bool isStub = false,
    bool isRecommendations = false,
    bool isPlanning = false,
    bool isExecution = false,
  }) {
    return GestureDetector(
      onTap: () {
        if (isRecommendations) {
          context.push('/recommendations');
        } else if (isPlanning) {
          context.push('/planning');
        } else if (isExecution) {
          context.push('/execution');
        } else {
          final encodedTitle = Uri.encodeQueryComponent(title);
          context.push('/module-hub?title=$encodedTitle&isStub=$isStub');
        }
      },
      child: Container(
        width: isFullWidth ? double.infinity : null,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF182E23) : const Color(0xFF131A17),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? const Color(0xFF234B36) : const Color(0xFF1A241F),
            width: 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF1E3A2C) : const Color(0xFF19251F),
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isSelected ? const Color(0xFF6EDC9E) : const Color(0xFF5A8066),
                size: 24,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: isSelected ? const Color(0xFF234B36).withValues(alpha: 0.5) : Colors.transparent,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$itemCount items',
                style: TextStyle(
                  color: isSelected ? const Color(0xFF6EDC9E) : const Color(0xFF436551),
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
