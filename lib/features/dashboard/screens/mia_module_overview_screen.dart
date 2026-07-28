import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/zheng_theme.dart';
import 'package:dairy_frontend/shared/widgets/display/ai_assistant_avatar.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';
import 'package:dairy_frontend/features/auth/providers/auth_provider.dart';

class MiaModuleOverviewScreen extends StatefulWidget {
  final String moduleName;

  const MiaModuleOverviewScreen({super.key, required this.moduleName});

  @override
  State<MiaModuleOverviewScreen> createState() => _MiaModuleOverviewScreenState();
}

class _MiaModuleOverviewScreenState extends State<MiaModuleOverviewScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (widget.moduleName == 'Staff') {
        context.read<StaffProvider>().loadStaff();
        context.read<StaffProvider>().loadRoles();
      } else if (widget.moduleName == 'Products') {
        context.read<ProductProvider>().loadFamilies();
        context.read<ProductProvider>().loadSKUs();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ZhengTheme.bg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              const AiAssistantAvatar(size: 64, mood: AiMood.smiling),
              const SizedBox(height: 16),
              const Text(
                'M I A',
                style: TextStyle(
                  color: ZhengTheme.amber,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 4,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                'Here\'s your ${widget.moduleName} overview.',
                style: const TextStyle(color: ZhengTheme.textSec, fontSize: 16),
              ),
              const SizedBox(height: 24),
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: ZhengTheme.surface,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.arrow_back_rounded, color: ZhengTheme.textSec, size: 16),
                          const SizedBox(width: 8),
                          Text('All Modules', style: TextStyle(color: ZhengTheme.textSec, fontSize: 13)),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(_iconFor(widget.moduleName), color: ZhengTheme.primaryLight, size: 20),
                  const SizedBox(width: 8),
                  Text(
                    widget.moduleName,
                    style: const TextStyle(color: ZhengTheme.text, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _buildModuleContent(),
            ],
          ),
        ),
      ),
    );
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'Dashboard':
        return Icons.dashboard_rounded;
      case 'Products':
        return Icons.category_rounded;
      case 'Retailers':
        return Icons.store_rounded;
      case 'Inventory':
        return Icons.inventory_2_rounded;
      case 'Planning & Delivery':
        return Icons.route_rounded;
      case 'Collections':
        return Icons.payments_rounded;
      case 'Staff':
        return Icons.people_rounded;
      default:
        return Icons.widgets_rounded;
    }
  }

  Widget _buildModuleContent() {
    if (widget.moduleName == 'Dashboard') {
      return _buildDashboardOverview();
    } else if (widget.moduleName == 'Staff') {
      return _buildStaffOverview();
    } else if (widget.moduleName == 'Products') {
      return _buildProductsOverview();
    } else {
      // Default placeholder for other modules
      return Center(
        child: Padding(
          padding: const EdgeInsets.only(top: 40),
          child: Column(
            children: [
              Icon(Icons.construction_rounded, size: 48, color: ZhengTheme.textMuted),
              const SizedBox(height: 16),
              const Text('Coming soon', style: TextStyle(color: ZhengTheme.text, fontSize: 16, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      );
    }
  }

  Widget _buildDashboardOverview() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('KEY METRICS', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _kpiCard('Retailers', '0', Icons.store_rounded, ZhengTheme.primaryLight),
            _kpiCard('Deliveries', '0', Icons.local_shipping_rounded, ZhengTheme.amber),
            _kpiCard('Collections', '₹0.0', Icons.payments_rounded, ZhengTheme.primary),
            _kpiCard('Pending', '0', Icons.receipt_long_rounded, ZhengTheme.amber),
            _kpiCard('Low Stock', '0', Icons.warning_rounded, ZhengTheme.primary),
            _kpiCard('Outstanding', '₹0.0', Icons.more_horiz_rounded, ZhengTheme.primaryLight),
          ],
        ),
        const SizedBox(height: 32),
        Text('RECENT ACTIVITY', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        _activityItem('Order #1023 delivered', '2 min ago', Icons.check_circle_rounded, ZhengTheme.primary),
        _activityItem('New retailer added', '15 min ago', Icons.person_add_rounded, ZhengTheme.primaryLight),
        _activityItem('Stock updated - Milk', '1 hr ago', Icons.inventory_2_rounded, ZhengTheme.amber),
        _activityItem('Payment collected', '2 hr ago', Icons.payments_rounded, ZhengTheme.primary),
      ],
    );
  }

  Widget _buildStaffOverview() {
    final provider = context.watch<StaffProvider>();
    final authProvider = context.watch<AuthProvider>();
    final canCreateRoles = authProvider.hasPermission('Roles.Create');
    final canInviteStaff = authProvider.hasPermission('Users.Create');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('TEAM OVERVIEW', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _kpiCard('Total', provider.totalStaff.toString(), Icons.people_rounded, ZhengTheme.primaryLight, columns: 4),
            _kpiCard('Active', provider.activeStaff.toString(), Icons.check_circle_rounded, ZhengTheme.primary, columns: 4),
            _kpiCard('Pending', provider.pendingInvitations.toString(), Icons.hourglass_empty_rounded, ZhengTheme.amber, columns: 4),
            _kpiCard('Inactive', provider.inactiveStaff.toString(), Icons.person_off_rounded, ZhengTheme.textMuted, columns: 4),
          ],
        ),
        const SizedBox(height: 32),
        Text('ALL STAFF', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        if (provider.isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (provider.staffList.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('No team members yet', style: TextStyle(color: ZhengTheme.textMuted, fontSize: 13))))
        else
          ...provider.staffList.map((staff) {
            final hasName = (staff.firstName?.isNotEmpty == true) || (staff.lastName?.isNotEmpty == true);
            final displayName = hasName ? '${staff.firstName ?? ''} ${staff.lastName ?? ''}'.trim() : (staff.email ?? 'Invited User');
            return _activityItem(
                displayName,
                staff.status,
                Icons.person_rounded,
                staff.status == 'active' ? ZhengTheme.primary : ZhengTheme.amber,
            );
          }),
        const SizedBox(height: 32),
        Text('ROLES', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        if (provider.isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (provider.roleList.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('No roles configured', style: TextStyle(color: ZhengTheme.textMuted, fontSize: 13))))
        else
          ...provider.roleList.map((role) => _activityItem(
                role.name,
                role.description ?? '',
                Icons.admin_panel_settings_rounded,
                ZhengTheme.primaryLight,
              )),
        const SizedBox(height: 16),
        if (canCreateRoles) ...[
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _showCreateRoleSheet(context),
              icon: const Icon(Icons.add_rounded, color: ZhengTheme.primaryLight),
              label: const Text('Create a Role', style: TextStyle(color: ZhengTheme.primaryLight, fontSize: 15, fontWeight: FontWeight.w600)),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                side: const BorderSide(color: ZhengTheme.primaryLight),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
          const SizedBox(height: 32),
        ],
        if (canInviteStaff) ...[
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showInviteStaffSheet(context),
              icon: const Icon(Icons.person_add_rounded, color: Colors.white),
              label: const Text('Invite a Team Member', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2E7D32),
                padding: const EdgeInsets.symmetric(vertical: 16),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildProductsOverview() {
    final provider = context.watch<ProductProvider>();
    final authProvider = context.watch<AuthProvider>();
    final canCreateProducts = authProvider.hasPermission('Products.Create');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('PRODUCTS OVERVIEW', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        Wrap(
          spacing: 12,
          runSpacing: 12,
          children: [
            _kpiCard('Families', provider.totalFamilies.toString(), Icons.category_rounded, ZhengTheme.primaryLight),
            _kpiCard('Total SKUs', provider.totalSKUs.toString(), Icons.inventory_2_rounded, ZhengTheme.amber),
            _kpiCard('Active SKUs', provider.activeSKUs.toString(), Icons.check_circle_rounded, ZhengTheme.primary),
          ],
        ),
        const SizedBox(height: 32),
        Text('SKUs', style: TextStyle(color: ZhengTheme.textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1.5)),
        const SizedBox(height: 16),
        if (provider.isLoading)
          const Center(child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()))
        else if (provider.skuList.isEmpty)
          Center(child: Padding(padding: const EdgeInsets.all(16), child: Text('No SKUs configured yet', style: TextStyle(color: ZhengTheme.textMuted, fontSize: 13))))
        else
          ...provider.skuList.map((sku) => _activityItem(
                sku.displayName,
                sku.skuName,
                Icons.inventory_rounded,
                ZhengTheme.primary,
              )),
        const SizedBox(height: 32),
        if (canCreateProducts) ...[
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showCreateFamilySheet(context),
                  icon: const Icon(Icons.category_rounded, color: ZhengTheme.primaryLight),
                  label: const Text('Add Family', style: TextStyle(color: ZhengTheme.primaryLight, fontSize: 14, fontWeight: FontWeight.w600)),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    side: const BorderSide(color: ZhengTheme.primaryLight),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _showCreateSKUSheet(context),
                  icon: const Icon(Icons.add_rounded, color: Colors.white),
                  label: const Text('Add SKU', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF2E7D32),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  void _showInviteStaffSheet(BuildContext context) {
    final emailController = TextEditingController();
    final firstNameController = TextEditingController();
    final lastNameController = TextEditingController();
    bool isInviting = false;
    String? selectedRoleId;
    final provider = context.read<StaffProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: ZhengTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Invite Staff', style: TextStyle(color: ZhengTheme.text, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(firstNameController, 'First Name')),
                        const SizedBox(width: 12),
                        Expanded(child: _buildTextField(lastNameController, 'Last Name')),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: emailController,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      cursorColor: ZhengTheme.primaryLight,
                      decoration: InputDecoration(
                        hintText: 'Enter email address',
                        hintStyle: TextStyle(color: ZhengTheme.textSec),
                        filled: true,
                        fillColor: ZhengTheme.bg,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
                        ),
                      ),
                    ),
                    if (provider.roleList.isNotEmpty) ...[
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: selectedRoleId,
                        dropdownColor: ZhengTheme.surface,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Select Role (Optional)',
                          hintStyle: TextStyle(color: ZhengTheme.textSec),
                          filled: true,
                          fillColor: ZhengTheme.bg,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
                          ),
                        ),
                        items: provider.roleList.map((role) {
                          return DropdownMenuItem(
                            value: role.id,
                            child: Text(role.name, style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() => selectedRoleId = value);
                        },
                      ),
                    ],
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: isInviting ? null : () async {
                          if (emailController.text.isEmpty || firstNameController.text.isEmpty) return;
                          setState(() => isInviting = true);
                          
                          final authProvider = context.read<AuthProvider>();
                          final error = await provider.inviteStaff(
                            email: emailController.text.trim(),
                            firstName: firstNameController.text.trim(),
                            lastName: lastNameController.text.trim(),
                            roleIds: selectedRoleId != null ? [selectedRoleId!] : [],
                            organizationId: authProvider.organizationId,
                          );
                          
                          if (context.mounted) {
                            if (error == null) {
                              context.pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('Invitation sent successfully')),
                              );
                            } else {
                              setState(() => isInviting = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isInviting
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Send Invite', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  void _showCreateRoleSheet(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    bool isCreating = false;
    final provider = context.read<StaffProvider>();

    showModalBottomSheet(
      context: context,
      backgroundColor: ZhengTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Create Role', style: TextStyle(color: ZhengTheme.text, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  _buildTextField(nameController, 'Role Name (e.g., store_manager)'),
                  const SizedBox(height: 16),
                  _buildTextField(descController, 'Description'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isCreating ? null : () async {
                        if (nameController.text.isEmpty) return;
                        setState(() => isCreating = true);
                        
                        final roleCode = nameController.text.trim().toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '_');
                        final error = await provider.createRole(
                          roleCode,
                          nameController.text.trim(),
                          descController.text.trim(),
                        );
                        
                        if (context.mounted) {
                          if (error == null) {
                            context.pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Role created successfully')),
                            );
                          } else {
                            setState(() => isCreating = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error)),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isCreating
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Create Role', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showCreateFamilySheet(BuildContext context) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    String? selectedCategoryId;
    bool isCreating = false;
    final provider = context.read<ProductProvider>();
    provider.loadCategories();

    showModalBottomSheet(
      context: context,
      backgroundColor: ZhengTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Create Family', style: TextStyle(color: ZhengTheme.text, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 20),
                  if (provider.categories.isNotEmpty) ...[
                    DropdownButtonFormField<String>(
                      value: selectedCategoryId,
                      dropdownColor: ZhengTheme.surface,
                      style: const TextStyle(color: Colors.white, fontSize: 15),
                      decoration: InputDecoration(
                        hintText: 'Select Category',
                        hintStyle: TextStyle(color: ZhengTheme.textSec),
                        filled: true,
                        fillColor: ZhengTheme.bg,
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
                        ),
                      ),
                      items: provider.categories.map((c) {
                        return DropdownMenuItem(value: c.id, child: Text(c.name, style: const TextStyle(color: Colors.white)));
                      }).toList(),
                      onChanged: (v) => setState(() => selectedCategoryId = v),
                    ),
                    const SizedBox(height: 16),
                  ],
                  _buildTextField(nameController, 'Family Name (e.g., dairy)'),
                  const SizedBox(height: 16),
                  _buildTextField(descController, 'Description'),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isCreating ? null : () async {
                        if (nameController.text.isEmpty) return;
                        if (selectedCategoryId == null && provider.categories.isNotEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Please select a category')),
                          );
                          return;
                        }
                        setState(() => isCreating = true);
                        
                        final error = await provider.createFamily(
                          name: nameController.text.trim(),
                          description: descController.text.trim(),
                          categoryId: selectedCategoryId ?? '',
                        );
                        
                        if (context.mounted) {
                          if (error == null) {
                            context.pop();
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Family created successfully')),
                            );
                          } else {
                            setState(() => isCreating = false);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text(error)),
                            );
                          }
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2E7D32),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: isCreating
                          ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                          : const Text('Create Family', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            );
          }
        );
      },
    );
  }

  void _showCreateSKUSheet(BuildContext context) {
    final codeController = TextEditingController();
    final nameController = TextEditingController();
    final priceController = TextEditingController();
    String? selectedFamilyId;
    String? selectedUnitId;
    String? selectedPackageId;
    bool isCreating = false;
    final provider = context.read<ProductProvider>();
    provider.loadUnits();
    provider.loadPackages();

    showModalBottomSheet(
      context: context,
      backgroundColor: ZhengTheme.surface,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
                left: 20,
                right: 20,
                top: 24,
              ),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Create SKU', style: TextStyle(color: ZhengTheme.text, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 20),
                    if (provider.familyList.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        value: selectedFamilyId,
                        dropdownColor: ZhengTheme.surface,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Select Family',
                          hintStyle: TextStyle(color: ZhengTheme.textSec),
                          filled: true,
                          fillColor: ZhengTheme.bg,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
                          ),
                        ),
                        items: provider.familyList.map((f) {
                          return DropdownMenuItem(
                            value: f.id,
                            child: Text(f.name, style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedFamilyId = value),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (provider.units.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        value: selectedUnitId,
                        dropdownColor: ZhengTheme.surface,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Select Unit',
                          hintStyle: TextStyle(color: ZhengTheme.textSec),
                          filled: true,
                          fillColor: ZhengTheme.bg,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
                          ),
                        ),
                        items: provider.units.map((u) {
                          return DropdownMenuItem(
                            value: u.id,
                            child: Text('${u.name} (${u.symbol ?? u.code})', style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedUnitId = value),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (provider.packages.isNotEmpty) ...[
                      DropdownButtonFormField<String>(
                        value: selectedPackageId,
                        dropdownColor: ZhengTheme.surface,
                        style: const TextStyle(color: Colors.white, fontSize: 15),
                        decoration: InputDecoration(
                          hintText: 'Select Package Type',
                          hintStyle: TextStyle(color: ZhengTheme.textSec),
                          filled: true,
                          fillColor: ZhengTheme.bg,
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
                          ),
                        ),
                        items: provider.packages.map((p) {
                          return DropdownMenuItem(
                            value: p.id,
                            child: Text(p.name, style: const TextStyle(color: Colors.white)),
                          );
                        }).toList(),
                        onChanged: (value) => setState(() => selectedPackageId = value),
                      ),
                      const SizedBox(height: 16),
                    ],
                    _buildTextField(codeController, 'SKU Code (e.g., MILK_500ML)'),
                    const SizedBox(height: 16),
                    _buildTextField(nameController, 'Display Name (e.g., Milk 500ml)'),
                    const SizedBox(height: 16),
                    _buildTextField(priceController, 'Selling Price (e.g., 25.0)'),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: (isCreating || (provider.familyList.isNotEmpty && selectedFamilyId == null)) ? null : () async {
                          if (codeController.text.isEmpty || nameController.text.isEmpty) return;
                          if (selectedUnitId == null && provider.units.isNotEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please select a unit')),
                            );
                            return;
                          }
                          if (selectedPackageId == null && provider.packages.isNotEmpty) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Please select a package type')),
                            );
                            return;
                          }
                          setState(() => isCreating = true);
                          
                          final req = ProductSKUCreateRequest(
                            familyId: selectedFamilyId ?? '',
                            skuName: codeController.text.trim(),
                            measurementQuantity: 1,
                            measurementUnitId: selectedUnitId ?? '',
                            packageTypeId: selectedPackageId ?? '',
                            sellingPrice: double.tryParse(priceController.text.trim()) ?? 0,
                          );
                          
                          final error = await provider.createSKU(req);
                          
                          if (context.mounted) {
                            if (error == null) {
                              context.pop();
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(content: Text('SKU created successfully')),
                              );
                            } else {
                              setState(() => isCreating = false);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error)),
                              );
                            }
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2E7D32),
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        child: isCreating
                            ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                            : const Text('Create SKU', style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],
                ),
              ),
            );
          }
        );
      },
    );
  }

  Widget _kpiCard(String label, String value, IconData icon, Color color, {int columns = 3}) {
    final width = (MediaQuery.of(context).size.width - 40 - (12 * (columns - 1))) / columns;
    return SizedBox(
      width: width,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: ZhengTheme.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: ZhengTheme.cardBorder),
        ),
        child: Column(
          children: [
            Icon(icon, size: 20, color: color),
            const SizedBox(height: 12),
            Text(value, style: const TextStyle(color: ZhengTheme.text, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text(label, style: TextStyle(color: ZhengTheme.textSec, fontSize: 11), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  Widget _activityItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: ZhengTheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: ZhengTheme.cardBorder),
            ),
            child: Icon(icon, size: 16, color: color),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(title, style: const TextStyle(color: ZhengTheme.text, fontSize: 14))),
          Text(time, style: TextStyle(color: ZhengTheme.textMuted, fontSize: 12)),
        ],
      ),
    );
  }
  Widget _buildTextField(TextEditingController controller, String hint) {
    return TextField(
      controller: controller,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      cursorColor: ZhengTheme.primaryLight,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: ZhengTheme.textSec),
        filled: true,
        fillColor: ZhengTheme.bg,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ZhengTheme.primary, width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: ZhengTheme.primaryLight, width: 2),
        ),
      ),
    );
  }
}
