import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/daily_supply_planning/models/planning_models.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class PlanningBatchCard extends StatelessWidget {
  final PlanningBatch batch;
  final VoidCallback onTap;
  final VoidCallback onGenerateManifest;
  final VoidCallback onReview;
  final VoidCallback onApprove;
  final VoidCallback onRegenerate;
  final VoidCallback onCancel;

  const PlanningBatchCard({
    super.key,
    required this.batch,
    required this.onTap,
    required this.onGenerateManifest,
    required this.onReview,
    required this.onApprove,
    required this.onRegenerate,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: _getStatusColor(batch.status.value).withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: Row(
              children: [
                Icon(
                  _getStatusIcon(batch.status.value),
                  color: _getStatusColor(batch.status.value),
                  size: 24,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Planning Batch',
                        style: TextStyle(
                          color: Colors.white54,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        batch.id,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getStatusColor(batch.status.value).withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    batch.status.value.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),

          // Content
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildDetailRow('Planning Date', batch.planningDate.toString().split(' ')[0]),
                _buildDetailRow('Planning Session', batch.planningSession),
                _buildDetailRow('Total Retailers', batch.totalRetailers.toString()),
                _buildDetailRow('Total Items', batch.totalItems.toString()),
                _buildDetailRow('Total Exceptions', batch.totalExceptions.toString()),
                const SizedBox(height: 12),

                // Action buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildActionButton(
                      context,
                      'View Details',
                      Icons.visibility,
                      scGreen,
                      () => onTap(),
                    ),
                    _buildActionButton(
                      context,
                      'Generate Manifest',
                      Icons.add_chart,
                      scGold,
                      () => onGenerateManifest(),
                    ),
                    if (batch.status == PlanningStatus.draft)
                      _buildActionButton(
                        context,
                        'Review',
                        Icons.rate_review,
                        const Color(0xFF2196F3),
                        () => onReview(),
                      ),
                    if (batch.status == PlanningStatus.reviewed)
                      _buildActionButton(
                        context,
                        'Approve',
                        Icons.check_circle,
                        const Color(0xFF4CAF50),
                        () => onApprove(),
                      ),
                    if (batch.status == PlanningStatus.reviewed)
                      _buildActionButton(
                        context,
                        'Regenerate',
                        Icons.refresh,
                        const Color(0xFFFF9800),
                        () => onRegenerate(),
                      ),
                    if (batch.status == PlanningStatus.draft || batch.status == PlanningStatus.reviewed)
                      _buildActionButton(
                        context,
                        'Cancel',
                        Icons.cancel,
                        const Color(0xFFD32F2F),
                        () => onCancel(),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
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
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(color: Colors.white54, fontSize: 12),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 12),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButton(
    BuildContext context,
    String label,
    IconData icon,
    Color color,
    VoidCallback onTap,
  ) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              border: Border.all(color: color.withValues(alpha: 0.3)),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Column(
              children: [
                Icon(icon, color: color, size: 20),
                const SizedBox(height: 4),
                Text(
                  label,
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return Icons.drafts;
      case 'generated':
        return Icons.cloud_done;
      case 'reviewed':
        return Icons.rate_review;
      case 'approved':
        return Icons.check_circle;
      case 'cancelled':
        return Icons.cancel;
      case 'completed':
        return Icons.task_alt;
      default:
        return Icons.calendar_today;
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'draft':
        return Colors.white54;
      case 'generated':
        return const Color(0xFF2196F3);
      case 'reviewed':
        return const Color(0xFFFF9800);
      case 'approved':
        return const Color(0xFF4CAF50);
      case 'cancelled':
        return const Color(0xFFD32F2F);
      case 'completed':
        return const Color(0xFF4CAF50);
      default:
        return Colors.white54;
    }
  }
}
