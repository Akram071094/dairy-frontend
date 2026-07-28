import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/widgets/price_card.dart';
import 'package:dairy_frontend/features/products/widgets/pricing_modal.dart';

class PricingManagementScreen extends StatefulWidget {
  final String skuId;
  final String skuName;
  const PricingManagementScreen({super.key, required this.skuId, required this.skuName});

  @override
  State<PricingManagementScreen> createState() => _PricingManagementScreenState();
}

class _PricingManagementScreenState extends State<PricingManagementScreen> {
  @override
  void initState() {
    super.initState();
    context.read<ProductProvider>().loadPricing(widget.skuId);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      appBar: AppBar(
        backgroundColor: AppColors.surface,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pricing', style: AppTypography.h3.copyWith(color: AppColors.text, fontSize: 18)),
            Text(widget.skuName, style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.add_rounded),
            onPressed: () => showModalBottomSheet(
              context: context,
              isScrollControlled: true,
              backgroundColor: Colors.transparent,
              builder: (_) => Container(
                decoration: const BoxDecoration(
                  color: AppColors.surfaceDim,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                child: PricingModal(skuId: widget.skuId),
              ),
            ),
          ),
        ],
      ),
      body: provider.pricingList.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.currency_rupee_rounded, size: 64, color: AppColors.textSecondary.withOpacity(0.3)),
                  const SizedBox(height: 12),
                  Text('No pricing history', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                ],
              ),
            )
          : ListView(
              padding: const EdgeInsets.symmetric(vertical: 8),
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Text('Current & Past Pricing', style: AppTypography.h4.copyWith(color: AppColors.text)),
                ),
                ...provider.pricingList.map((p) => PriceCard(pricing: p)),
              ],
            ),
    );
  }
}
