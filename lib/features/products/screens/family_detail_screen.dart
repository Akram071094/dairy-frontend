import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/widgets/sku_card.dart';
import 'package:dairy_frontend/features/products/screens/sku_detail_screen.dart';
import 'package:dairy_frontend/features/products/widgets/add_sku_modal.dart';
import 'package:dairy_frontend/features/products/widgets/edit_family_modal.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';

class FamilyDetailScreen extends StatefulWidget {
  final String familyId;
  final String familyName;
  const FamilyDetailScreen({super.key, required this.familyId, required this.familyName});

  @override
  State<FamilyDetailScreen> createState() => _FamilyDetailScreenState();
}

class _FamilyDetailScreenState extends State<FamilyDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductProvider>().loadSKUs(familyId: widget.familyId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final family = provider.familyList.where((f) => f.id == widget.familyId).firstOrNull;
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(widget.familyName, style: AppTypography.h3.copyWith(color: AppColors.text)),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              final provider = context.read<ProductProvider>();
              if (v == 'edit') {
                _showEditFamilyModal(family);
              } else if (v == 'archive') {
                final error = await provider.archiveFamily(widget.familyId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              } else if (v == 'activate') {
                final error = await provider.activateFamily(widget.familyId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              } else if (v == 'deactivate') {
                final error = await provider.deactivateFamily(widget.familyId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              } else if (v == 'restore') {
                final error = await provider.restoreFamily(widget.familyId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit Family')),
              if (family?.status.name != 'archived')
                const PopupMenuItem(value: 'archive', child: Text('Archive')),
              if (family?.status.name == 'draft' || family?.status.name == 'inactive')
                const PopupMenuItem(value: 'activate', child: Text('Activate')),
              if (family?.status.name == 'active')
                const PopupMenuItem(value: 'deactivate', child: Text('Deactivate')),
              if (family?.status.name == 'archived')
                const PopupMenuItem(value: 'restore', child: Text('Restore')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await context.read<ProductProvider>().loadSKUs(familyId: widget.familyId);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (family != null) ...[
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.radiusMd,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(family.name, style: AppTypography.h2.copyWith(color: AppColors.text)),
                          ),
                          _StatusBadge(family.status),
                        ],
                      ),
                      if (family.description != null && family.description!.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Text(family.description!, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
                      ],
                      if (family.category != null) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: AppColors.primaryLight,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            family.category!.name,
                            style: AppTypography.caption.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _StatRow(icon: Icons.production_quantity_limits_rounded, value: '${provider.skuList.length}', label: 'SKUs'),
                          const SizedBox(width: 24),
                          _StatRow(
                            icon: Icons.calendar_today_rounded,
                            value: family.createdAt != null ? '${family.createdAt!.day}/${family.createdAt!.month}/${family.createdAt!.year}' : '-',
                            label: 'Created',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SKUs', style: AppTypography.h4.copyWith(color: AppColors.text)),
                  TextButton.icon(
                    onPressed: () => _showAddSKUModal(),
                    icon: const Icon(Icons.add, size: 18),
                    label: const Text('Add SKU'),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (provider.isLoading)
                const Center(child: Padding(
                  padding: EdgeInsets.all(32),
                  child: CircularProgressIndicator(),
                ))
              else if (provider.skuList.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(32),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: AppDimensions.radiusLg,
                  ),
                  child: Column(
                    children: [
                      Icon(Icons.widgets_rounded, size: 48, color: AppColors.textSecondary.withOpacity(0.3)),
                      const SizedBox(height: 12),
                      Text('No SKUs in this family', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                    ],
                  ),
                )
              else
                ...provider.skuList.map((sku) => SKUCard(
                  sku: sku,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => SKUDetailScreen(skuId: sku.id, skuName: sku.displayName.isNotEmpty ? sku.displayName : sku.skuName),
                    ),
                  ),
                )),
            ],
          ),
        ),
      ),
    );
  }

  void _showAddSKUModal() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDim,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: AddSKUModal(
          preSelectedFamilyId: widget.familyId,
        ),
      ),
    );
  }

  void _showEditFamilyModal(dynamic family) {
    if (family == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDim,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: EditFamilyModal(family: family),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final dynamic status;
  const _StatusBadge(this.status);

  @override
  Widget build(BuildContext context) {
    final color = status.name == 'active' ? AppColors.success : AppColors.textSecondary;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.name.toUpperCase(),
        style: AppTypography.caption.copyWith(color: color, fontWeight: FontWeight.w600, fontSize: 10),
      ),
    );
  }
}

class _StatRow extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  const _StatRow({required this.icon, required this.value, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 6),
        Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        const SizedBox(width: 4),
        Text(label, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
      ],
    );
  }
}
