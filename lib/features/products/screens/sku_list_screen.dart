import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/widgets/add_sku_modal.dart';
import 'package:dairy_frontend/features/products/widgets/add_family_modal.dart';
import 'package:dairy_frontend/features/products/screens/family_list_screen.dart';
import 'package:dairy_frontend/features/products/screens/sku_detail_screen.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';

class SKUListScreen extends StatefulWidget {
  const SKUListScreen({super.key});

  @override
  State<SKUListScreen> createState() => _SKUListScreenState();
}

class _SKUListScreenState extends State<SKUListScreen> {
  @override
  void initState() {
    super.initState();
    final p = context.read<ProductProvider>();
    p.loadFamilies();
    p.loadSKUs();
  }

  void _showAddSKU() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDim,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: const AddSKUModal(),
      ),
    );
  }

  void _showAddFamily() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDim,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: const AddFamilyModal(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final sp = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        scrolledUnderElevation: 0.5,
        title: Text('Products', style: AppTypography.h3.copyWith(color: AppColors.text)),
        actions: [
          IconButton(
            icon: const Icon(Icons.folder_rounded),
            tooltip: 'Families',
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const FamilyListScreen())),
          ),
          IconButton(
            icon: const Icon(Icons.add_box_outlined),
            tooltip: 'Add Family',
            onPressed: _showAddFamily,
          ),
        ],
      ),
      body: _body(sp),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSKU,
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.textOnPrimary,
        icon: const Icon(Icons.add),
        label: const Text('Add SKU'),
      ),
    );
  }

  Widget _body(ProductProvider sp) {
    if (sp.isLoading && sp.skuList.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }
    if (sp.error != null && sp.skuList.isEmpty) {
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
                onPressed: () { sp.loadFamilies(); sp.loadSKUs(); },
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }
    if (sp.familyList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.inventory_2_rounded, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text('No product families yet', style: AppTypography.h3.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Create a family first, then add SKUs', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _showAddFamily,
              icon: const Icon(Icons.add, size: 18),
              label: const Text('Create Family'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
            ),
          ],
        ),
      );
    }
    if (sp.skuList.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.widgets_rounded, size: 64, color: AppColors.textSecondary),
            const SizedBox(height: 16),
            Text('No SKUs yet', style: AppTypography.h3.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Tap Add SKU to create your first product', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          ],
        ),
      );
    }
    return RefreshIndicator(
      onRefresh: () async { await sp.loadSKUs(); await sp.loadFamilies(); },
      child: ListView.builder(
        padding: AppDimensions.screenPadding.copyWith(top: 8),
        itemCount: sp.skuList.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                '${sp.activeSKUs} active  \u00B7  ${sp.totalSKUs - sp.activeSKUs} inactive',
                style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
              ),
            );
          }
          final s = sp.skuList[index - 1];
          return _skuTile(s);
        },
      ),
    );
  }

  Widget _skuTile(dynamic s) {
    final statusColor = s.status.name == 'active' ? AppColors.success : AppColors.textSecondary;
    final statusLabel = s.status.name == 'active' ? 'Active' : s.status.name == 'inactive' ? 'Inactive' : 'Draft';
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusMd),
      color: AppColors.surface,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: AppColors.primaryLight,
          child: Icon(Icons.widgets_rounded, color: AppColors.primary, size: 20),
        ),
        title: Text(s.displayName.isNotEmpty ? s.displayName : s.skuName, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(s.skuName, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 4),
            Row(
              children: [
                Text('\u20B9${s.sellingPrice.toStringAsFixed(2)}', style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600, color: AppColors.text)),
                const SizedBox(width: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(color: statusColor.withOpacity(0.1), borderRadius: BorderRadius.circular(12)),
                  child: Text(statusLabel, style: TextStyle(fontSize: 11, color: statusColor, fontWeight: FontWeight.w500)),
                ),
              ],
            ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textSecondary),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SKUDetailScreen(
              skuId: s.id,
              skuName: s.displayName.isNotEmpty ? s.displayName : s.skuName,
            ),
          ),
        ),
      ),
    );
  }
}
