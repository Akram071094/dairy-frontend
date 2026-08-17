import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/features/daily_supply_planning/models/planning_models.dart';
import 'package:dairy_frontend/features/daily_supply_planning/providers/daily_supply_planning_provider.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class ManifestDetailsDialog extends StatefulWidget {
  final String batchId;

  const ManifestDetailsDialog({super.key, required this.batchId});

  @override
  State<ManifestDetailsDialog> createState() => _ManifestDetailsDialogState();
}

class _ManifestDetailsDialogState extends State<ManifestDetailsDialog> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DailySupplyPlanningProvider>().loadManifestDetails(widget.batchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<DailySupplyPlanningProvider>(
      builder: (context, provider, child) {
        if (provider.isLoading) {
          return _buildLoadingWidget();
        }

        if (provider.error != null) {
          return _buildErrorWidget(context, provider);
        }

        if (provider.deliveryManifests.isEmpty) {
          return _buildEmptyWidget();
        }

        return _buildContentWidget(context, provider);
      },
    );
  }

  Widget _buildLoadingWidget() {
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: scGreen),
            SizedBox(height: 16),
            Text('Loading manifest details...', style: TextStyle(color: Colors.white)),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorWidget(BuildContext context, DailySupplyPlanningProvider provider) {
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            const Text(
              'Error loading manifest details',
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              provider.error ?? 'Unknown error occurred',
              style: const TextStyle(color: Colors.white54, fontSize: 14),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () => context.read<DailySupplyPlanningProvider>().loadManifestDetails(widget.batchId),
              icon: const Icon(Icons.refresh, color: Colors.white),
              label: const Text('Retry', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: scGreen,
                foregroundColor: const Color(0xFF0F1513),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyWidget() {
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, color: Colors.white54, size: 64),
            SizedBox(height: 16),
            Text(
              'No manifest details available',
              style: TextStyle(color: Colors.white, fontSize: 16),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildContentWidget(BuildContext context, DailySupplyPlanningProvider provider) {
    final manifest = provider.deliveryManifests.first;
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 600, maxHeight: 700),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Delivery Manifest Details',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, color: Colors.white54),
                ),
              ],
            ),
            const Divider(color: Colors.white24, height: 32),
            _buildDetailRow('Manifest ID', manifest.id),
            _buildDetailRow('Planning Batch ID', manifest.planningBatchId),
            _buildDetailRow('Manifest Date', manifest.manifestDate.toString().split(' ')[0]),
            _buildDetailRow('Status', manifest.status),
            _buildDetailRow('Total Retailers', manifest.totalRetailers.toString()),
            _buildDetailRow('Total Items', manifest.totalItems.toString()),
            _buildDetailRow('Total Quantity', manifest.totalQuantity.toStringAsFixed(2)),
            const SizedBox(height: 24),
            const Text(
              'Manifest Items',
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: ListView.builder(
                itemCount: manifest.items.length,
                itemBuilder: (context, index) {
                  final item = manifest.items[index];
                  return _buildManifestItemCard(item, index + 1);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 150,
            child: Text(
              '$label:',
              style: const TextStyle(color: Colors.white54, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildManifestItemCard(ManifestItem item, int index) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101613),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: scGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Center(
                  child: Text(
                    index.toString(),
                    style: const TextStyle(
                      color: scGreen,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.skuName,
                      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      item.retailerName,
                      style: const TextStyle(color: Colors.white54, fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildItemDetailChip('SKU ID', item.skuId),
              _buildItemDetailChip('Retailer ID', item.retailerId),
              _buildItemDetailChip('Quantity', item.quantity.toString()),
              _buildItemDetailChip('Unit', item.unit),
              _buildItemDetailChip('Status', item.status),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildItemDetailChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: scField,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scBorder),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Colors.white54, fontSize: 11),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }
}
