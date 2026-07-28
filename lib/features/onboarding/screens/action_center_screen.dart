import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';
import 'package:dairy_frontend/core/router/app_router.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';
import 'package:dairy_frontend/features/onboarding/providers/onboarding_provider.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class ActionCenterScreen extends StatefulWidget {
  const ActionCenterScreen({super.key});

  @override
  State<ActionCenterScreen> createState() => _ActionCenterScreenState();
}

class _ActionCenterScreenState extends State<ActionCenterScreen> {
  final _storage = const FlutterSecureStorage();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadStatus();
  }

  Future<void> _loadStatus() async {
    final orgId = await _storage.read(key: AppConstants.currentOrgIdKey);
    if (orgId != null && orgId.isNotEmpty && mounted) {
      await context.read<OnboardingProvider>().loadStatus(orgId);
    }
    if (mounted) {
      setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        backgroundColor: AppColors.surface,
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final provider = context.watch<OnboardingProvider>();
    final status = provider.status;
    final steps = status?.steps;

    final hasOrg = steps?.createOrganization ?? false;
    final hasProfile = steps?.businessProfile ?? false;
    final hasBranding = steps?.branding ?? false;
    final hasPrefs = steps?.preferences ?? false;

    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Onboarding', style: AppTypography.h3.copyWith(color: AppColors.text)),
        actions: [
          if (hasOrg)
            TextButton.icon(
              icon: const Icon(Icons.dashboard_rounded, color: AppColors.primary, size: 20),
              label: Text('Dashboard', style: AppTypography.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
              onPressed: () {
                context.go(AppRouter.dashView);
              },
            ),
          IconButton(
            icon: const Icon(Icons.logout_rounded, color: AppColors.textSecondary),
            onPressed: () async {
              await context.read<AuthProvider>().logout();
              if (mounted) context.go(AppRouter.welcome);
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Complete Setup', style: AppTypography.h1.copyWith(color: AppColors.text)),
            const SizedBox(height: 8),
            Text(
              'Please complete all steps to activate your business.',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 32),
            _buildStepCard(
              title: '1. Register Business',
              description: 'Set up your core organization details.',
              icon: Icons.business_rounded,
              isCompleted: hasOrg,
              isLocked: false,
              onTap: () async {
                await context.push('${AppRouter.actionCenter}/business-setup');
                _loadStatus();
              },
            ),
            const SizedBox(height: 16),
            _buildStepCard(
              title: '2. Business Profile',
              description: 'Add your operational and tax details.',
              icon: Icons.assignment_rounded,
              isCompleted: hasProfile,
              isLocked: !hasOrg,
              onTap: () async {
                await context.push('${AppRouter.actionCenter}/business-profile');
                _loadStatus();
              },
            ),
            const SizedBox(height: 16),
            _buildStepCard(
              title: '3. Branding',
              description: 'Configure your logos and colors.',
              icon: Icons.color_lens_rounded,
              isCompleted: hasBranding,
              isLocked: !hasProfile,
              onTap: () async {
                await context.push('${AppRouter.actionCenter}/branding');
                _loadStatus();
              },
            ),
            const SizedBox(height: 16),
            _buildStepCard(
              title: '4. Preferences',
              description: 'Set currency, timezone, and communication settings.',
              icon: Icons.settings_rounded,
              isCompleted: hasPrefs,
              isLocked: !hasBranding,
              onTap: () async {
                await context.push('${AppRouter.actionCenter}/preferences');
                _loadStatus();
              },
            ),
            const SizedBox(height: 16),
            _buildStepCard(
              title: '5. Review & Activate',
              description: 'Review your details and go live.',
              icon: Icons.rocket_launch_rounded,
              isCompleted: status?.isComplete ?? false,
              isLocked: !hasPrefs,
              onTap: () async {
                await context.push('${AppRouter.actionCenter}/review');
                _loadStatus();
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStepCard({
    required String title,
    required String description,
    required IconData icon,
    required bool isCompleted,
    required bool isLocked,
    required VoidCallback onTap,
  }) {
    final bgColor = isCompleted
        ? AppColors.primaryLight.withOpacity(0.1)
        : (isLocked ? AppColors.surface : AppColors.surface);
    final borderColor = isCompleted
        ? AppColors.primary.withOpacity(0.5)
        : (isLocked ? AppColors.border.withOpacity(0.5) : AppColors.primary);
    final iconColor = isCompleted
        ? AppColors.primary
        : (isLocked ? AppColors.textSecondary.withOpacity(0.5) : AppColors.primaryLight);
    final textColor = isLocked ? AppColors.textSecondary.withOpacity(0.5) : AppColors.text;

    return GestureDetector(
      onTap: isLocked ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: AppDimensions.radiusMd,
          border: Border.all(color: borderColor),
          boxShadow: isLocked || isCompleted ? [] : [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.1),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isCompleted ? AppColors.primary : (isLocked ? AppColors.surfaceDim : AppColors.primaryLight.withOpacity(0.2)),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCompleted ? Icons.check_circle_rounded : (isLocked ? Icons.lock_rounded : icon),
                color: isCompleted ? Colors.white : iconColor,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppTypography.h4.copyWith(color: textColor)),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: AppTypography.bodySmall.copyWith(
                      color: isLocked ? AppColors.textSecondary.withOpacity(0.5) : AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isLocked ? AppColors.textSecondary.withOpacity(0.3) : AppColors.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
