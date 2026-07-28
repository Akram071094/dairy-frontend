import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';
import 'package:dairy_frontend/features/staff_management/widgets/staff_list_sheet.dart';
import 'package:dairy_frontend/features/staff_management/widgets/invite_staff_sheet.dart';
import 'package:dairy_frontend/features/staff_management/widgets/manage_roles_sheet.dart';

class StaffScreen extends StatefulWidget {
  const StaffScreen({super.key});
  @override
  State<StaffScreen> createState() => _StaffScreenState();
}

class _StaffScreenState extends State<StaffScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final orgId = context.read<AuthProvider>().organizationId;
      context.read<StaffProvider>().loadStaff(organizationId: orgId);
    });
  }

  void _showList() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const StaffListSheet(),
    );
  }

  void _showInvite() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const InviteStaffSheet(),
    );
  }

  void _showRoles() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => const ManageRolesSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<StaffProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        title: Text('Staff', style: AppTypography.h3.copyWith(color: AppColors.text)),
        actions: [
          IconButton(
            icon: const Icon(Icons.search_rounded),
            tooltip: 'Search Staff',
            onPressed: _showList,
          ),
          IconButton(
            icon: const Icon(Icons.manage_accounts_rounded),
            tooltip: 'Manage Roles',
            onPressed: _showRoles,
          ),
        ],
      ),
      body: _body(sp),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showInvite,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        icon: const Icon(Icons.person_add_rounded),
        label: const Text('Invite'),
      ),
    );
  }

  Widget _body(StaffProvider sp) {
    if (sp.isLoading && sp.staffList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sp.error != null && sp.staffList.isEmpty) {
      return Center(
        child: Padding(
          padding: AppDimensions.screenPadding,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline_rounded, size: 48, color: AppColors.error),
              const SizedBox(height: 16),
              Text(sp.error!, style: AppTypography.bodySmall.copyWith(color: AppColors.error)),
              const SizedBox(height: 16),
              TextButton.icon(
                onPressed: () {
                  final orgId = context.read<AuthProvider>().organizationId;
                  sp.loadStaff(organizationId: orgId);
                },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (sp.staffList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.people_outline_rounded, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text('No staff yet', style: AppTypography.h3.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Tap Invite to add your first team member', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async {
        final orgId = context.read<AuthProvider>().organizationId;
        await sp.loadStaff(organizationId: orgId);
      },
      child: ListView.builder(
        padding: AppDimensions.screenPadding.copyWith(top: 8),
        itemCount: sp.staffList.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${sp.activeStaff} active  \u00B7  ${sp.pendingInvitations} pending  \u00B7  ${sp.inactiveStaff} inactive',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            );
          }
          final s = sp.staffList[index - 1];
          return _staffTile(s);
        },
      ),
    );
  }

  Widget _staffTile(dynamic s) {
    final statusColor = s.status == 'active'
        ? AppColors.success
        : s.status == 'pending'
            ? AppColors.warning
            : AppColors.error;
    final statusLabel = s.status == 'active'
        ? 'Active'
        : s.status == 'pending'
            ? 'Pending'
            : 'Inactive';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusMd),
      color: AppColors.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Text(s.initials, style: AppTypography.bodySmall.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600)),
        ),
        title: Text(s.fullName, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.email, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
              child: Text(statusLabel, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        onTap: _showList,
      ),
    );
  }
}
