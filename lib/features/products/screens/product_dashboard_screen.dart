import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/widgets/add_family_modal.dart';
import 'package:dairy_frontend/features/products/widgets/add_sku_modal.dart';
import 'package:dairy_frontend/features/products/screens/family_list_screen.dart';
import 'package:dairy_frontend/features/products/screens/family_detail_screen.dart';
import 'package:dairy_frontend/features/products/screens/reference_data_screen.dart';
import 'package:dairy_frontend/features/products/screens/global_search_screen.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';

class ProductDashboardScreen extends StatefulWidget {
  const ProductDashboardScreen({super.key});

  @override
  State<ProductDashboardScreen> createState() => _ProductDashboardScreenState();
}

class _ProductDashboardScreenState extends State<ProductDashboardScreen> {
  @override
  void initState() {
    super.initState();
    final p = context.read<ProductProvider>();
    p.loadFamilies();
    p.loadSKUs();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Products', style: AppTypography.h3.copyWith(color: AppColors.text)),
        actions: [
          IconButton(
            icon: Icon(Icons.search_rounded, color: AppColors.textSecondary),
            onPressed: () => _pushScreen(context, const GlobalSearchScreen()),
          ),
          IconButton(
            icon: Icon(Icons.tune_rounded, color: AppColors.textSecondary),
            onPressed: () => _pushScreen(context, const ReferenceDataScreen()),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.loadFamilies();
          await provider.loadSKUs();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildStatsRow(provider),
              const SizedBox(height: 24),
              Text('Quick Actions', style: AppTypography.h4.copyWith(color: AppColors.text)),
              const SizedBox(height: 12),
              _buildQuickActions(context, provider),
              const SizedBox(height: 24),
              Text('Product Families', style: AppTypography.h4.copyWith(color: AppColors.text)),
              const SizedBox(height: 12),
              if (provider.isLoading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ))
              else if (provider.familyList.isEmpty)
                _buildEmptyState()
              else
                ...provider.familyList.take(5).map((f) => _buildFamilyRow(context, f)),
              if (provider.familyList.length > 5) ...[
                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () => _pushScreen(context, const FamilyListScreen()),
                    child: const Text('View All Families'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(ProductProvider provider) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppDimensions.radiusMd,
            ),
            child: Column(
              children: [
                Icon(Icons.inventory_2_rounded, color: AppColors.primary, size: 28),
                const SizedBox(height: 8),
                Text('${provider.totalFamilies}', style: AppTypography.h2.copyWith(color: AppColors.text)),
                Text('Families', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: AppDimensions.radiusMd,
            ),
            child: Column(
              children: [
                Icon(Icons.widgets_rounded, color: AppColors.secondary, size: 28),
                const SizedBox(height: 8),
                Text('${provider.totalSKUs}', style: AppTypography.h2.copyWith(color: AppColors.text)),
                Text('SKUs', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActions(BuildContext context, ProductProvider provider) {
    return Row(
      children: [
        Expanded(
          child: _ActionTile(
            icon: Icons.inventory_2_rounded,
            label: 'Add Family',
            onTap: () => showModalBottomSheet(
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
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _ActionTile(
            icon: Icons.widgets_rounded,
            label: 'Add SKU',
            onTap: () => showModalBottomSheet(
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
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildFamilyRow(BuildContext context, dynamic family) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
      ),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: AppDimensions.radiusSm,
          ),
          child: Icon(Icons.inventory_2_rounded, color: AppColors.primary, size: 20),
        ),
        title: Text(family.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('${family.skuCount} SKUs', style: AppTypography.caption),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => FamilyDetailScreen(familyId: family.id, familyName: family.name),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
      ),
      child: Column(
        children: [
          Icon(Icons.inventory_2_rounded, size: 48, color: AppColors.textSecondary.withOpacity(0.3)),
          const SizedBox(height: 12),
          Text('No product families yet', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 4),
          Text('Tap "Add Family" to get started', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        ],
      ),
    );
  }

  void _pushScreen(BuildContext context, Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }
}

class _ActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _ActionTile({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppDimensions.radiusMd,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDimensions.radiusMd,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 20),
            child: Column(
              children: [
                Icon(icon, color: AppColors.primary, size: 32),
                const SizedBox(height: 8),
                Text(label, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
