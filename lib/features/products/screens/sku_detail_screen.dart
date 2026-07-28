import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/widgets/price_card.dart';
import 'package:dairy_frontend/features/products/widgets/pricing_modal.dart';
import 'package:dairy_frontend/features/products/screens/pricing_management_screen.dart';
import 'package:dairy_frontend/features/products/widgets/edit_sku_modal.dart';

class SKUDetailScreen extends StatefulWidget {
  final String skuId;
  final String skuName;
  const SKUDetailScreen({super.key, required this.skuId, required this.skuName});

  @override
  State<SKUDetailScreen> createState() => _SKUDetailScreenState();
}

class _SKUDetailScreenState extends State<SKUDetailScreen> {
  @override
  void initState() {
    super.initState();
    final provider = context.read<ProductProvider>();
    provider.loadSKU(widget.skuId);
    provider.loadPricing(widget.skuId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    final sku = provider.skuList.where((s) => s.id == widget.skuId).firstOrNull;

    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Text(widget.skuName, style: AppTypography.h3.copyWith(color: AppColors.text), maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          PopupMenuButton<String>(
            onSelected: (v) async {
              final provider = context.read<ProductProvider>();
              if (v == 'edit') {
                _showEditSKUModal(sku);
              } else if (v == 'archive') {
                final error = await provider.archiveSKU(widget.skuId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              } else if (v == 'activate') {
                final error = await provider.activateSKU(widget.skuId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              } else if (v == 'deactivate') {
                final error = await provider.deactivateSKU(widget.skuId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              } else if (v == 'restore') {
                final error = await provider.restoreSKU(widget.skuId);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error), backgroundColor: Colors.red.shade700));
                }
              }
            },
            itemBuilder: (_) => [
              const PopupMenuItem(value: 'edit', child: Text('Edit SKU')),
              if (sku?.status.name != 'archived')
                const PopupMenuItem(value: 'archive', child: Text('Archive')),
              if (sku?.status.name == 'draft' || sku?.status.name == 'inactive')
                const PopupMenuItem(value: 'activate', child: Text('Activate')),
              if (sku?.status.name == 'active')
                const PopupMenuItem(value: 'deactivate', child: Text('Deactivate')),
              if (sku?.status.name == 'archived')
                const PopupMenuItem(value: 'restore', child: Text('Restore')),
            ],
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await provider.loadPricing(widget.skuId);
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (sku != null) ...[
                _buildInfoCard(sku),
                const SizedBox(height: 16),
                _buildMeasurementCard(sku),
                const SizedBox(height: 24),
                Text('Pricing', style: AppTypography.h4.copyWith(color: AppColors.text)),
                const SizedBox(height: 12),
                if (provider.pricingList.isEmpty)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: AppDimensions.radiusMd,
                    ),
                    child: Column(
                      children: [
                        Text('No pricing configured', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: _showPricingModal,
                          child: const Text('Add Pricing'),
                        ),
                      ],
                    ),
                  )
                else
                  ...provider.pricingList.map((p) => PriceCard(
                    pricing: p,
                    onTap: () => _showPricingModal(p),
                  )),
                const SizedBox(height: 16),
                Center(
                  child: TextButton.icon(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PricingManagementScreen(skuId: widget.skuId, skuName: widget.skuName),
                      ),
                    ),
                    icon: const Icon(Icons.history_rounded, size: 18),
                    label: const Text('View Price History'),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoCard(dynamic sku) {
    return Container(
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
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  color: AppColors.primaryLight,
                  borderRadius: AppDimensions.radiusMd,
                ),
                child: Icon(Icons.widgets_rounded, color: AppColors.primary, size: 24),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(sku.displayName, style: AppTypography.h4.copyWith(fontWeight: FontWeight.w600)),
                    Text(sku.skuName, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              _StatusBadge(sku.status),
            ],
          ),
          const SizedBox(height: 16),
          if (sku.barcode != null && sku.barcode!.isNotEmpty)
            _detailRow('Barcode', sku.barcode!),
          _detailRow('Selling Price', '₹${sku.sellingPrice.toStringAsFixed(2)}'),
          if (sku.costPrice > 0)
            _detailRow('Cost Price', '₹${sku.costPrice.toStringAsFixed(2)}'),
          _detailRow('Inventory Tracking', sku.inventoryTracking ? 'Enabled' : 'Disabled'),
        ],
      ),
    );
  }

  Widget _buildMeasurementCard(dynamic sku) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Measurement', style: AppTypography.h4.copyWith(color: AppColors.text)),
          const SizedBox(height: 12),
          if (sku.measurementUnit != null)
            _detailRow('Unit', '${sku.measurementQuantity} ${sku.measurementUnit!.symbol ?? sku.measurementUnit!.name}'),
          if (sku.packageType != null)
            _detailRow('Package', sku.packageType!.name),
        ],
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary)),
          Text(value, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }

  void _showPricingModal([dynamic existing]) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDim,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: PricingModal(skuId: widget.skuId, existingPricing: existing),
      ),
    );
  }

  void _showEditSKUModal(dynamic sku) {
    if (sku == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => Container(
        decoration: const BoxDecoration(
          color: AppColors.surfaceDim,
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: EditSKUModal(sku: sku),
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
