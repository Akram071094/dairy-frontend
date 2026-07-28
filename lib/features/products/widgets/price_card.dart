import 'package:flutter/material.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class PriceCard extends StatelessWidget {
  final Pricing pricing;
  final VoidCallback? onTap;

  const PriceCard({super.key, required this.pricing, this.onTap});

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isActive = pricing.status == EntityStatus.active &&
        (pricing.effectiveFrom == null || pricing.effectiveFrom!.isBefore(now)) &&
        (pricing.effectiveTo == null || pricing.effectiveTo!.isAfter(now));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        color: isActive ? AppColors.successLight : AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
        border: Border.all(
          color: isActive ? AppColors.success.withOpacity(0.3) : AppColors.border,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppDimensions.radiusMd,
        child: InkWell(
          onTap: onTap,
          borderRadius: AppDimensions.radiusMd,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: isActive ? AppColors.success.withOpacity(0.12) : AppColors.border.withOpacity(0.3),
                    borderRadius: AppDimensions.radiusSm,
                  ),
                  child: Icon(
                    Icons.currency_rupee_rounded,
                    color: isActive ? AppColors.success : AppColors.textSecondary,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            pricing.priceType.toUpperCase(),
                            style: AppTypography.caption.copyWith(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          if (isActive)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppColors.success.withOpacity(0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                'ACTIVE',
                                style: AppTypography.caption.copyWith(
                                  color: AppColors.success,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '₹${pricing.price.toStringAsFixed(2)}',
                        style: AppTypography.h2.copyWith(color: AppColors.text),
                      ),
                      if (pricing.effectiveFrom != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          'From ${_formatDate(pricing.effectiveFrom!)}',
                          style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime d) => '${d.day}/${d.month}/${d.year}';
}
