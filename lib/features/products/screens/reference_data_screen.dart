import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';

class ReferenceDataScreen extends StatefulWidget {
  const ReferenceDataScreen({super.key});

  @override
  State<ReferenceDataScreen> createState() => _ReferenceDataScreenState();
}

class _ReferenceDataScreenState extends State<ReferenceDataScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    final p = context.read<ProductProvider>();
    p.loadUnits();
    p.loadPackages();
    p.loadCategories();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text('Reference Data', style: AppTypography.h3.copyWith(color: AppColors.text)),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textSecondary,
          tabs: const [
            Tab(text: 'Units'),
            Tab(text: 'Packages'),
            Tab(text: 'Categories'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildUnitList(provider),
          _buildPackageList(provider),
          _buildCategoryList(provider),
        ],
      ),
    );
  }

  Widget _buildUnitList(ProductProvider provider) {
    if (provider.units.isEmpty) {
      return Center(
        child: Text('No units configured', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.units.length,
      itemBuilder: (_, i) {
        final u = provider.units[i];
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
              child: Center(
                child: Text(u.symbol ?? u.code, style: AppTypography.bodySmall.copyWith(
                  color: AppColors.primary, fontWeight: FontWeight.w600,
                )),
              ),
            ),
            title: Text(u.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text(u.code, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            trailing: u.status == 'active'
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('ACTIVE', style: AppTypography.caption.copyWith(
                      color: AppColors.success, fontSize: 9, fontWeight: FontWeight.w600,
                    )),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildPackageList(ProductProvider provider) {
    if (provider.packages.isEmpty) {
      return Center(
        child: Text('No package types configured', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.packages.length,
      itemBuilder: (_, i) {
        final p = provider.packages[i];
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
                color: AppColors.secondaryLight,
                borderRadius: AppDimensions.radiusSm,
              ),
              child: Icon(Icons.inventory_rounded, color: AppColors.secondary, size: 20),
            ),
            title: Text(p.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text(p.code, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            trailing: p.status == 'active'
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('ACTIVE', style: AppTypography.caption.copyWith(
                      color: AppColors.success, fontSize: 9, fontWeight: FontWeight.w600,
                    )),
                  )
                : null,
          ),
        );
      },
    );
  }

  Widget _buildCategoryList(ProductProvider provider) {
    if (provider.categories.isEmpty) {
      return Center(
        child: Text('No categories configured', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
      );
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: provider.categories.length,
      itemBuilder: (_, i) {
        final c = provider.categories[i];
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
              child: Icon(Icons.category_rounded, color: AppColors.primary, size: 20),
            ),
            title: Text(c.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
            subtitle: Text(c.code, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
            trailing: c.status == 'active'
                ? Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: AppColors.success.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('ACTIVE', style: AppTypography.caption.copyWith(
                      color: AppColors.success, fontSize: 9, fontWeight: FontWeight.w600,
                    )),

                    )
                : null,
          ),
        );
      },
    );
  }
}
