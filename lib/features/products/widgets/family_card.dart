import 'package:flutter/material.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class FamilyCard extends StatelessWidget {
  final ProductFamily family;
  final VoidCallback onTap;

  const FamilyCard({super.key, required this.family, required this.onTap});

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
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _statusColor.withOpacity(0.12),
                    borderRadius: AppDimensions.radiusMd,
                  ),
                  child: Icon(Icons.inventory_2_rounded, color: _statusColor, size: 24),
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
                              family.name,
                              style: AppTypography.h4.copyWith(fontWeight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          _StatusBadge(status: family.status),
                        ],
                      ),
                      const SizedBox(height: 4),
                      if (family.category != null)
                        Text(
                          family.category!.name,
                          style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
                        ),
                      const SizedBox(height: 6),
                      Row(
                        children: [
                          Icon(Icons.production_quantity_limits_rounded, size: 14, color: AppColors.textSecondary),
                          const SizedBox(width: 4),
                          Text(
                            '${family.skuCount} SKUs',
                            style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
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

  Color get _statusColor {
    switch (family.status) {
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
