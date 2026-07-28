import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';
import 'package:dairy_frontend/features/staff_management/models/staff_model.dart';
import 'package:dairy_frontend/features/staff_management/models/role_model.dart';

class StaffRoleSheet extends StatefulWidget {
  final StaffModel staff;
  const StaffRoleSheet({super.key, required this.staff});

  @override
  State<StaffRoleSheet> createState() => _StaffRoleSheetState();
}

class _StaffRoleSheetState extends State<StaffRoleSheet> {
  bool _initialLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _initialLoading = true);
    final provider = context.read<StaffProvider>();
    await Future.wait([
      provider.loadRoles(),
      provider.loadUserRoles(widget.staff.id),
    ]);
    if (mounted) setState(() => _initialLoading = false);
  }

  Future<void> _toggle(RoleModel role, bool assign) async {
    final provider = context.read<StaffProvider>();
    final error = await provider.toggleUserRole(widget.staff.id, role.id, assign);
    if (mounted && error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: AppColors.error),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<StaffProvider>();
    return Padding(
      padding: const EdgeInsets.only(left: 24, right: 24, top: 24, bottom: 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              CircleAvatar(
                radius: 20,
                backgroundColor: AppColors.primaryLight,
                child: Text(
                  widget.staff.initials,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.staff.fullName.isNotEmpty ? widget.staff.fullName : widget.staff.email,
                      style: AppTypography.body.copyWith(fontWeight: FontWeight.w600),
                    ),
                    if (widget.staff.fullName.isNotEmpty)
                      Text(widget.staff.email, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Text('Assign Roles', style: AppTypography.h3),
          const SizedBox(height: 4),
          Text(
            'Turn on roles to assign them to this staff member.',
            style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: 16),
          if (_initialLoading || provider.userRolesLoading)
            const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: CircularProgressIndicator(),
              ),
            )
          else if (provider.roleList.isEmpty)
            Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Icon(Icons.admin_panel_settings_outlined, size: 40,
                        color: AppColors.textSecondary.withValues(alpha: 0.5)),
                    const SizedBox(height: 8),
                    Text('No roles available', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: provider.roleList.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final role = provider.roleList[index];
                  final assigned = provider.userRoleIds.contains(role.id);
                  return _RoleToggleTile(
                    role: role,
                    assigned: assigned,
                    onToggle: (val) => _toggle(role, val),
                  );
                },
              ),
            ),
        ],
      ),
    );
  }
}

class _RoleToggleTile extends StatelessWidget {
  final RoleModel role;
  final bool assigned;
  final ValueChanged<bool> onToggle;

  const _RoleToggleTile({
    required this.role,
    required this.assigned,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: assigned ? AppColors.primaryLight : AppColors.surface,
            child: Icon(Icons.shield_rounded, size: 16,
                color: assigned ? AppColors.primary : AppColors.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(role.name, style: AppTypography.body.copyWith(fontWeight: FontWeight.w500)),
                if (role.description.isNotEmpty)
                  Text(role.description, style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      maxLines: 1, overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          Switch(
            value: assigned,
            onChanged: onToggle,
            activeColor: AppColors.primary,
          ),
        ],
      ),
    );
  }
}
