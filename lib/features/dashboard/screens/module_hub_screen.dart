import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/retailers/providers/retailer_provider.dart';
import 'package:dairy_frontend/features/daily_supply_planning/providers/daily_supply_planning_provider.dart';
import 'package:dairy_frontend/features/daily_supply_planning/models/planning_models.dart';
import 'package:dairy_frontend/features/daily_supply_planning/screens/planning_batch_form_dialog.dart';
import 'package:dairy_frontend/features/daily_supply_planning/screens/manifest_details_dialog.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class ModuleHubScreen extends StatefulWidget {
  final String title;
  final bool isStub;

  const ModuleHubScreen({super.key, required this.title, this.isStub = false});

  @override
  State<ModuleHubScreen> createState() => _ModuleHubScreenState();
}

class _ModuleHubScreenState extends State<ModuleHubScreen> {
  @override
  void initState() {
    super.initState();
    if (!widget.isStub) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        if (widget.title == 'Staff') {
          context.read<StaffProvider>().loadStaff();
        } else if (widget.title == 'Products') {
          context.read<ProductProvider>().loadProducts();
        } else if (widget.title == 'Retailers') {
          context.read<RetailerProvider>().loadRetailers();
        } else if (widget.title == 'Planning & Delivery') {
          context.read<DailySupplyPlanningProvider>().loadPlanningBatches();
        }
      });
    }
  }

  IconData _getIcon() {
    switch (widget.title) {
      case 'Staff': return Icons.people_rounded;
      case 'Products': return Icons.category_rounded;
      case 'Retailers': return Icons.store_rounded;
      case 'Inventory': return Icons.inventory_2_rounded;
      case 'Planning & Delivery': return Icons.route_rounded;
      case 'Collections': return Icons.payments_rounded;
      default: return Icons.dashboard_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0A0F0D), // Very dark
      floatingActionButton: _buildFloatingActionButton(),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header area
              Column(
                children: [
                  Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFB300),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFFFFB300).withValues(alpha: 0.15),
                          blurRadius: 30,
                          spreadRadius: 10,
                        ),
                      ],
                    ),
                    child: const Icon(Icons.auto_awesome, color: Colors.white, size: 36),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'M I A',
                    style: TextStyle(
                      color: Color(0xFFFFB300),
                      fontWeight: FontWeight.bold,
                      letterSpacing: 4,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Center(
                child: Text(
                  'Here\'s your ${widget.title} overview.',
                  style: const TextStyle(
                    color: Color(0xFF8A9A92),
                    fontSize: 15,
                  ),
                ),
              ),
              const SizedBox(height: 32),
              
              // Navigation row
              Row(
                children: [
                  GestureDetector(
                    onTap: () => context.pop(),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF131A17),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.arrow_back, color: Color(0xFF7A9386), size: 16),
                          SizedBox(width: 8),
                          Text(
                            'All Modules',
                            style: TextStyle(
                              color: Color(0xFF7A9386),
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Icon(_getIcon(), color: const Color(0xFF6EDC9E), size: 20),
                  const SizedBox(width: 8),
                  Text(
                    widget.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 32),

              // Dynamic content based on module
              if (widget.title == 'Staff' && !widget.isStub)
                _buildStaffContent()
              else if (widget.title == 'Products' && !widget.isStub)
                _buildProductsContent()
              else if (widget.title == 'Retailers' && !widget.isStub)
                _buildRetailersContent()
              else if (widget.title == 'Planning & Delivery' && !widget.isStub)
                _buildPlanningContent()
              else
                _buildStubContent(widget.title.toUpperCase(), 'ALL ${widget.title.toUpperCase()}'),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStaffContent() {
    final staffProv = context.watch<StaffProvider>();
    final activeCount = staffProv.staffList.where((s) => s.status == 'active').length;
    final pendingCount = staffProv.staffList.where((s) => s.status == 'pending').length;
    final inactiveCount = staffProv.staffList.where((s) => s.status == 'inactive').length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('TEAM OVERVIEW'),
        const SizedBox(height: 16),
        _buildStatGrid([
          _StatData('Total', staffProv.totalStaff.toString(), Icons.people, const Color(0xFF6EDC9E)),
          _StatData('Active', activeCount.toString(), Icons.check_circle, const Color(0xFF6EDC9E)),
          _StatData('Pending', pendingCount.toString(), Icons.hourglass_empty, const Color(0xFFFFB300)),
          _StatData('Inactive', inactiveCount.toString(), Icons.person_off, const Color(0xFF5A6F62)),
        ]),
        const SizedBox(height: 32),
        _buildSectionTitle('ALL STAFF'),
        const SizedBox(height: 16),
        ...staffProv.staffList.map((s) => _buildListTile(
          s.role != null ? '${s.fullName} · ${s.role}' : s.fullName, 
          s.email, 
          s.status, 
          Icons.person,
          onTap: () => context.push('/staff-form', extra: s),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF7A9386)),
            color: const Color(0xFF131A17),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
              const PopupMenuItem(value: 'deactivate', child: Text('Deactivate', style: TextStyle(color: Color(0xFFE57373)))),
            ],
            onSelected: (val) {
              if (val == 'edit') {
                context.push('/staff-form', extra: s);
              } else if (val == 'deactivate') {
                context.read<StaffProvider>().deactivateStaff(s.id);
              }
            },
          ),
        )).toList(),
        if (staffProv.staffList.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text("No staff found", style: TextStyle(color: Color(0xFF7A9386)))),
          ),
        const SizedBox(height: 24),
        _buildSectionTitle('ROLES'),
        const SizedBox(height: 16),
        _buildRoleTile('Delivery Staff', 'The one who\'s responsible for delivering products', Icons.local_shipping),
        _buildRoleTile('CEO/Owner', 'Full system access', Icons.admin_panel_settings),
        _buildRoleTile('Manager', 'Management access', Icons.manage_accounts),
      ],
    );
  }

  Widget _buildStubContent(String overviewTitle, String listTitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('$overviewTitle OVERVIEW'),
        const SizedBox(height: 16),
        _buildStatGrid([
          _StatData('Total', '0', Icons.analytics_rounded, const Color(0xFF6EDC9E)),
          _StatData('Active', '0', Icons.check_circle, const Color(0xFF6EDC9E)),
          _StatData('Pending', '0', Icons.hourglass_empty, const Color(0xFFFFB300)),
        ]),
        const SizedBox(height: 32),
        _buildSectionTitle(listTitle),
        const SizedBox(height: 16),
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 24),
          child: Center(child: Text("No data available yet.", style: TextStyle(color: Color(0xFF7A9386)))),
        ),
      ],
    );
  }

  Widget _buildProductsContent() {
    final prodProv = context.watch<ProductProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('PRODUCTS OVERVIEW'),
        const SizedBox(height: 16),
        _buildStatGrid([
          _StatData('Total SKUs', prodProv.totalSkus.toString(), Icons.inventory_2, const Color(0xFF6EDC9E)),
          _StatData('Active', prodProv.activeSkus.toString(), Icons.check_circle, const Color(0xFF6EDC9E)),
          _StatData('Families', prodProv.totalFamilies.toString(), Icons.category, const Color(0xFFFFB300)),
          _StatData('Categories', prodProv.totalCategories.toString(), Icons.grid_view, const Color(0xFF5A6F62)),
        ]),
        const SizedBox(height: 32),
        _buildSectionTitle('FAMILIES & CATEGORIES'),
        const SizedBox(height: 16),
        ...prodProv.families.map((f) => _buildListTile(f.name, f.businessCode ?? '', 'Family', Icons.category, onTap: () => context.push('/product-family-form', extra: f),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF7A9386)),
            color: const Color(0xFF131A17),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
              const PopupMenuItem(value: 'archive', child: Text('Archive', style: TextStyle(color: Color(0xFFE57373)))),
            ],
            onSelected: (val) {
              if (val == 'edit') {
                context.push('/product-family-form', extra: f);
              } else if (val == 'archive') {
                context.read<ProductProvider>().archiveFamily(f.id);
              }
            },
          ),
        )).toList(),
        ...prodProv.categories.map((c) => _buildListTile(c.name, c.code, 'Category', Icons.style)).toList(),
        const SizedBox(height: 32),
        _buildSectionTitle('SKUs'),
        const SizedBox(height: 16),
        ...prodProv.skus.map((s) => _buildListTile(s.skuName, s.displayName, s.status.name, Icons.inventory_2, onTap: () => context.push('/product-sku-form', extra: s),
          trailing: PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, color: Color(0xFF7A9386)),
            color: const Color(0xFF131A17),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
              const PopupMenuItem(value: 'archive', child: Text('Archive', style: TextStyle(color: Color(0xFFE57373)))),
            ],
            onSelected: (val) {
              if (val == 'edit') {
                context.push('/product-sku-form', extra: s);
              } else if (val == 'archive') {
                context.read<ProductProvider>().archiveSKU(s.id);
              }
            },
          ),
        )).toList(),
        if (prodProv.skus.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text("No products found", style: TextStyle(color: Color(0xFF7A9386)))),
          ),
      ],
    );
  }

  Widget _buildRetailersContent() {
    final retProv = context.watch<RetailerProvider>();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('RETAILERS OVERVIEW'),
        const SizedBox(height: 16),
        _buildStatGrid([
          _StatData('Total', retProv.totalRetailers.toString(), Icons.store, const Color(0xFF6EDC9E)),
          _StatData('Active', retProv.activeRetailers.toString(), Icons.check_circle, const Color(0xFF6EDC9E)),
          _StatData('Pending', (retProv.totalRetailers - retProv.activeRetailers).toString(), Icons.hourglass_empty, const Color(0xFFFFB300)),
        ]),
        const SizedBox(height: 32),
        _buildSectionTitle('ALL RETAILERS'),
        const SizedBox(height: 16),
        ...retProv.retailers.map((r) => _buildListTile(r.displayName, r.legalName ?? r.businessCode ?? 'N/A', r.status.name, Icons.store_rounded, onTap: () => context.push('/retailers/${r.id}'))).toList(),
        if (retProv.retailers.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(child: Text("No retailers found", style: TextStyle(color: Color(0xFF7A9386)))),
          ),
      ],
    );
  }

  Widget _buildPlanningContent() {
    final planProv = context.watch<DailySupplyPlanningProvider>();
    final batches = planProv.planningBatches;
    final generated = batches.where((b) => b.status == PlanningStatus.generated).length;
    final approved = batches.where((b) => b.status == PlanningStatus.approved).length;
    final reviewed = batches.where((b) => b.status == PlanningStatus.reviewed).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionTitle('PLANNING OVERVIEW'),
        const SizedBox(height: 16),
        _buildStatGrid([
          _StatData('Total', batches.length.toString(), Icons.route_rounded, const Color(0xFF6EDC9E)),
          _StatData('Generated', generated.toString(), Icons.cloud_done, const Color(0xFF2196F3)),
          _StatData('Reviewed', reviewed.toString(), Icons.rate_review, const Color(0xFFFFB300)),
          _StatData('Approved', approved.toString(), Icons.check_circle, const Color(0xFF4CAF50)),
        ]),
        const SizedBox(height: 32),
        _buildSectionTitle('ALL PLANNING BATCHES'),
        const SizedBox(height: 16),
        if (planProv.isLoading && batches.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 32),
            child: Center(
              child: CircularProgressIndicator(color: Color(0xFF6EDC9E)),
            ),
          )
        else if (planProv.error != null && batches.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(planProv.error!, style: const TextStyle(color: Color(0xFFE57373))),
            ),
          )
        else if (batches.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No planning batches yet. Tap "Generate Plan" to create a daily manifest.',
                style: TextStyle(color: Color(0xFF7A9386)),
                textAlign: TextAlign.center,
              ),
            ),
          )
        else
          ...batches.map((b) => _buildPlanningTile(planProv, b)).toList(),
      ],
    );
  }

  Widget _buildPlanningTile(DailySupplyPlanningProvider provider, PlanningBatch batch) {
    final canReview = batch.status == PlanningStatus.draft || batch.status == PlanningStatus.generated;
    final canApproveRegenerate = batch.status == PlanningStatus.reviewed;
    final canCancel = batch.status == PlanningStatus.draft || batch.status == PlanningStatus.reviewed;

    return _buildListTile(
      '${batch.planningSession} · ${scDateOnly(batch.planningDate)}',
      batch.id,
      batch.status.value.toUpperCase(),
      Icons.calendar_month_rounded,
      onTap: () => context.push('/planning/${batch.id}'),
      trailing: PopupMenuButton<String>(
        icon: const Icon(Icons.more_vert, color: Color(0xFF7A9386)),
        color: const Color(0xFF131A17),
        itemBuilder: (context) => [
          const PopupMenuItem(value: 'view', child: Text('View Manifest', style: TextStyle(color: Colors.white))),
          const PopupMenuItem(value: 'modify', child: Text('Modify Items', style: TextStyle(color: Colors.white))),
          if (canReview)
            const PopupMenuItem(value: 'review', child: Text('Review', style: TextStyle(color: Colors.white))),
          if (canApproveRegenerate)
            const PopupMenuItem(value: 'approve', child: Text('Approve', style: TextStyle(color: Color(0xFF4CAF50)))),
          if (canApproveRegenerate)
            const PopupMenuItem(value: 'reject', child: Text('Reject / Send Back', style: TextStyle(color: Color(0xFFFF9800)))),
          if (canCancel)
            const PopupMenuItem(value: 'cancel', child: Text('Cancel', style: TextStyle(color: Color(0xFFE57373)))),
        ],
        onSelected: (val) => _handlePlanningAction(provider, batch, val),
      ),
    );
  }

  Future<void> _handlePlanningAction(DailySupplyPlanningProvider provider, PlanningBatch batch, String action) async {
    final messenger = ScaffoldMessenger.of(context);
    switch (action) {
      case 'view':
        _showManifest(batch);
        break;
      case 'modify':
        context.push('/planning/${batch.id}?tab=1');
        break;
      case 'review':
        await _confirmPlanningAction(
          title: 'Review',
          message: 'Review planning batch ${batch.id}?',
          action: () => provider.reviewPlanningBatch(batch.id),
        );
        break;
      case 'approve':
        await _confirmPlanningAction(
          title: 'Approve',
          message: 'Approve planning batch ${batch.id}?',
          action: () => provider.approvePlanningBatch(batch.id),
        );
        break;
      case 'reject':
        final reason = await _promptReason('Reject & Send Back', 'Rejection reason');
        if (reason == null) return;
        try {
          await provider.regeneratePlanningBatch(batch.id, notes: reason.trim().isEmpty ? null : reason.trim());
          messenger.showSnackBar(const SnackBar(content: Text('Sent back for changes')));
        } catch (e) {
          messenger.showSnackBar(SnackBar(content: Text('Reject failed: $e')));
        }
        break;
      case 'cancel':
        final reason = await _promptReason('Cancel Planning', 'Reason');
        if (reason == null || reason.trim().isEmpty) return;
        try {
          await provider.cancelPlanningBatch(batch.id, reason);
          messenger.showSnackBar(const SnackBar(content: Text('Cancelled')));
        } catch (e) {
          messenger.showSnackBar(SnackBar(content: Text('Cancel failed: $e')));
        }
        break;
    }
  }

  Future<void> _confirmPlanningAction({
    required String title,
    required String message,
    required Future<void> Function() action,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: const Color(0xFF131A17),
        title: Text(title, style: const TextStyle(color: Colors.white)),
        content: Text(message, style: const TextStyle(color: Color(0xFF7A9386))),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF7A9386))),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFF6EDC9E)),
            child: const Text('Confirm', style: TextStyle(color: Color(0xFF0F1513))),
          ),
        ],
      ),
    );
    if (confirmed != true) return;

    try {
      await action();
      messenger.showSnackBar(SnackBar(content: Text('$title successful')));
    } catch (e) {
      messenger.showSnackBar(SnackBar(content: Text('$title failed: $e')));
    }
  }

  Future<String?> _promptReason(String title, String label) async {
    final result = await showDialog<String>(
      context: context,
      builder: (dialogContext) => ReasonPromptDialog(title: title, label: label),
    );
    return result;
  }

  void _showManifest(PlanningBatch batch) {
    showDialog<void>(
      context: context,
      builder: (_) => ManifestDetailsDialog(batchId: batch.id),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF5A6F62),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildStatGrid(List<_StatData> stats) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 24) / 3;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stats.map((s) => _buildStatCard(s.label, s.value, s.icon, s.color, cardWidth)).toList(),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color iconColor, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF7A9386), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildListTile(String name, String email, String status, IconData icon, {VoidCallback? onTap, Widget? trailing}) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFF131A17),
          borderRadius: BorderRadius.circular(16),
        ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2D24),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF6EDC9E), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name.isNotEmpty ? name : email,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  '${email.isNotEmpty ? "$email • " : ""}$status',
                  style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13),
                ),
              ],
            ),
          ),
          trailing ?? const Icon(Icons.chevron_right, color: Color(0xFF3B4D42), size: 20),
        ],
      ),
    ),
  );
}

  Widget? _buildFloatingActionButton() {
    if (widget.isStub) return null;
    
    if (widget.title == 'Staff') {
      return FloatingActionButton.extended(
        backgroundColor: const Color(0xFF6EDC9E),
        foregroundColor: const Color(0xFF0F1513),
        icon: const Icon(Icons.person_add),
        label: const Text('Invite Staff', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => context.push('/staff-form'),
      );
    } else if (widget.title == 'Retailers') {
      return FloatingActionButton.extended(
        backgroundColor: const Color(0xFF6EDC9E),
        foregroundColor: const Color(0xFF0F1513),
        icon: const Icon(Icons.add),
        label: const Text('Add Retailer', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () => context.push('/retailer-form'),
      );
    } else if (widget.title == 'Products') {
      return FloatingActionButton.extended(
        backgroundColor: const Color(0xFF6EDC9E),
        foregroundColor: const Color(0xFF0F1513),
        icon: const Icon(Icons.add),
        label: const Text('Add Product', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () {
          showModalBottomSheet(
            context: context,
            backgroundColor: const Color(0xFF131A17),
            shape: const RoundedRectangleBorder(
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            builder: (context) => Padding(
              padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('What would you like to add?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 24),
                  ListTile(
                    leading: const Icon(Icons.category, color: Color(0xFF6EDC9E)),
                    title: const Text('Product Family', style: TextStyle(color: Colors.white)),
                    subtitle: const Text('Group similar products together', style: TextStyle(color: Color(0xFF7A9386))),
                    onTap: () {
                      context.pop();
                      context.push('/product-family-form');
                    },
                  ),
                  const Divider(color: Color(0xFF1A241F)),
                  ListTile(
                    leading: const Icon(Icons.inventory_2, color: Color(0xFF6EDC9E)),
                    title: const Text('Product SKU', style: TextStyle(color: Colors.white)),
                    subtitle: const Text('Add a specific product variation', style: TextStyle(color: Color(0xFF7A9386))),
                    onTap: () {
                      context.pop();
                      context.push('/product-sku-form');
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else if (widget.title == 'Planning & Delivery') {
      return FloatingActionButton.extended(
        backgroundColor: const Color(0xFF6EDC9E),
        foregroundColor: const Color(0xFF0F1513),
        icon: const Icon(Icons.add_chart),
        label: const Text('Generate Plan', style: TextStyle(fontWeight: FontWeight.bold)),
        onPressed: () async {
          final provider = context.read<DailySupplyPlanningProvider>();
          final messenger = ScaffoldMessenger.of(context);
          await showDialog<void>(
            context: context,
            builder: (dialogContext) => PlanningBatchFormDialog(
              onSubmit: (date, session, notes) async {
                await provider.generateDailyManifest(
                  planningDate: date,
                  planningSession: session,
                  notes: notes,
                );
              },
            ),
          );
          messenger.showSnackBar(const SnackBar(content: Text('Manifest generated')));
        },
      );
    }
    return null;
  }

  Widget _buildRoleTile(String title, String subtitle, IconData icon) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFF1E2D24),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: const Color(0xFF6EDC9E), size: 20),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13),
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right, color: Color(0xFF3B4D42), size: 20),
        ],
      ),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  _StatData(this.label, this.value, this.icon, this.color);
}
