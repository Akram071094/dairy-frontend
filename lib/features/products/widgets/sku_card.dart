import 'package:flutter/material.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class SKUCard extends StatelessWidget {
  final ProductSKU sku;
  final VoidCallback onTap;

  const SKUCard({super.key, required this.sku, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusLg,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppDimensions.radiusLg,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDimensions.radiusLg,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    borderRadius: AppDimensions.radiusMd,
                  ),
                  child: Icon(Icons.widgets_rounded, color: AppColors.primary, size: 24),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              sku.displayName.isNotEmpty ? sku.displayName : sku.skuName,
                              style: AppTypography.h4.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _StatusBadge(status: sku.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        sku.skuName,
                        style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                      ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          if (sku.measurementUnit != null) ...[
                            Icon(Icons.straighten, size: 14, color: AppColors.textSecondary),
                            const SizedBox(width: 4),
                            Text(
                              '${sku.measurementQuantity} ${sku.measurementUnit!.symbol ?? sku.measurementUnit!.name}',
                              style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                            ),
                            const SizedBox(width: 12),
                          ],
                          Icon(Icons.currency_rupee_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            sku.sellingPrice.toStringAsFixed(2),
                            style: AppTypography.caption.copyWith(
                              color: AppColors.text,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.chevron_right, color: AppColors.textSecondary.withOpacity(0.5)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final EntityStatus status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: _color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.value.toUpperCase(),
        style: AppTypography.caption.copyWith(
          color: _color,
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
      ),
    );
  }

  Color get _color {
    switch (status) {
      case EntityStatus.active:
        return AppColors.success;
      case EntityStatus.inactive:
        return AppColors.warning;
      case EntityStatus.archived:
        return AppColors.textSecondary;
      case EntityStatus.draft:
        return AppColors.textSecondary;
    }
  }
}
