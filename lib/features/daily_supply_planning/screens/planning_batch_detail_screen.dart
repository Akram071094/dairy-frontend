import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/features/daily_supply_planning/models/planning_models.dart';
import 'package:dairy_frontend/features/daily_supply_planning/providers/daily_supply_planning_provider.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class PlanningBatchDetailScreen extends StatefulWidget {
  final String batchId;
  final int initialTab;

  const PlanningBatchDetailScreen({super.key, required this.batchId, this.initialTab = 0});

  @override
  State<PlanningBatchDetailScreen> createState() => _PlanningBatchDetailScreenState();
}

class _PlanningBatchDetailScreenState extends State<PlanningBatchDetailScreen> {
  late int _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      context.read<DailySupplyPlanningProvider>().loadPlanningBatchDetail(widget.batchId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<DailySupplyPlanningProvider>();
    final batch = provider.selectedBatch;
    final manifest = provider.deliveryManifests.firstOrNull;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, batch),
            _buildTabBar(),
            Expanded(
              child: provider.isLoading && batch == null
                  ? const Center(child: CircularProgressIndicator(color: scGreen))
                  : _buildTabContent(provider, batch, manifest),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, PlanningBatch? batch) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
      child: Row(
        children: [
          IconButton(
            onPressed: () => context.pop(),
            icon: const Icon(Icons.arrow_back, color: Color(0xFF7A9386)),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Planning Batch',
                  style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 2),
                Text(
                  batch == null ? 'Loading...' : '${batch.planningSession} · ${scDateOnly(batch.planningDate)}',
                  style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          if (batch != null) _buildStatusChip(batch.status),
        ],
      ),
    );
  }

  Widget _buildStatusChip(PlanningStatus status) {
    final color = _statusColor(status);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Text(
        status.value.toUpperCase(),
        style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.bold),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Color _statusColor(PlanningStatus status) {
    switch (status) {
      case PlanningStatus.draft:
        return const Color(0xFF5A6F62);
      case PlanningStatus.generated:
        return const Color(0xFF2196F3);
      case PlanningStatus.reviewed:
        return const Color(0xFFFFB300);
      case PlanningStatus.approved:
        return const Color(0xFF4CAF50);
      case PlanningStatus.completed:
        return const Color(0xFF6EDC9E);
      case PlanningStatus.archived:
        return const Color(0xFF7A9386);
      case PlanningStatus.cancelled:
        return const Color(0xFFE57373);
    }
  }

  Widget _buildTabBar() {
    const tabs = ['Overview', 'Manifest', 'Exceptions'];
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F))),
      ),
      child: Row(
        children: [
          for (var i = 0; i < tabs.length; i++) ...[
            GestureDetector(
              onTap: () => setState(() => _currentTab = i),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(
                      color: _currentTab == i ? scGreen : Colors.transparent,
                      width: 2,
                    ),
                  ),
                ),
                child: Text(
                  tabs[i],
                  style: TextStyle(
                    color: _currentTab == i ? Colors.white : const Color(0xFF7A9386),
                    fontSize: 13,
                    fontWeight: _currentTab == i ? FontWeight.bold : FontWeight.w500,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 4),
          ],
        ],
      ),
    );
  }

  Widget _buildTabContent(DailySupplyPlanningProvider provider, PlanningBatch? batch, DeliveryManifest? manifest) {
    if (batch == null) {
      return Center(
        child: Text(
          provider.error ?? 'Failed to load planning batch',
          style: const TextStyle(color: Color(0xFFE57373)),
          textAlign: TextAlign.center,
        ),
      );
    }

    switch (_currentTab) {
      case 0:
        return _buildOverviewTab(provider, batch);
      case 1:
        return _buildManifestTab(provider, batch, manifest);
      default:
        return _buildExceptionsTab(provider);
    }
  }

  Widget _buildOverviewTab(DailySupplyPlanningProvider provider, PlanningBatch batch) {
    final summary = provider.selectedSummary;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionTitle('SUMMARY'),
        const SizedBox(height: 12),
        _buildStatGrid([
          _StatData('Retailers', batch.totalRetailers.toString(), Icons.store_rounded, const Color(0xFF6EDC9E)),
          _StatData('Items', batch.totalItems.toString(), Icons.inventory_2, const Color(0xFF2196F3)),
          _StatData('Quantity', summary?.totalQuantity.toStringAsFixed(1) ?? '-', Icons.shopping_cart, const Color(0xFFFFB300)),
          _StatData('Exceptions', batch.totalExceptions.toString(), Icons.warning_amber, const Color(0xFFE57373)),
        ]),
        const SizedBox(height: 24),
        _buildSectionTitle('BATCH DETAILS'),
        const SizedBox(height: 12),
        _buildDetailCard([
          _buildDetailRow('Batch ID', batch.id),
          _buildDetailRow('Planning Date', scDateOnly(batch.planningDate)),
          _buildDetailRow('Session', batch.planningSession),
          _buildDetailRow('Status', batch.status.value),
          _buildDetailRow('Notes', batch.notes?.isNotEmpty == true ? batch.notes! : '—'),
          _buildDetailRow('Created', batch.createdAt.toLocal().toString().split('.').first),
          _buildDetailRow('Version', batch.version.toString()),
          if (batch.generatedAt != null) _buildDetailRow('Generated', '${batch.generatedAt!.toLocal().toString().split('.').first}${batch.generatedBy != null ? ' by ${batch.generatedBy}' : ''}'),
          if (batch.reviewedAt != null) _buildDetailRow('Reviewed', '${batch.reviewedAt!.toLocal().toString().split('.').first}${batch.reviewedBy != null ? ' by ${batch.reviewedBy}' : ''}'),
          if (batch.approvedAt != null) _buildDetailRow('Approved', '${batch.approvedAt!.toLocal().toString().split('.').first}${batch.approvedBy != null ? ' by ${batch.approvedBy}' : ''}'),
          if (batch.regeneratedAt != null) _buildDetailRow('Regenerated', '${batch.regeneratedAt!.toLocal().toString().split('.').first}${batch.regeneratedBy != null ? ' by ${batch.regeneratedBy}' : ''}'),
          if (batch.cancelledAt != null) _buildDetailRow('Cancelled', '${batch.cancelledAt!.toLocal().toString().split('.').first}${batch.cancelledBy != null ? ' by ${batch.cancelledBy}' : ''}'),
          if (batch.cancellationReason != null && batch.cancellationReason!.isNotEmpty)
            _buildDetailRow('Cancel Reason', batch.cancellationReason!),
        ]),
        const SizedBox(height: 24),
        _buildSectionTitle('DETAILED SUMMARY'),
        const SizedBox(height: 12),
        _buildDetailCard([
          if (summary != null) ...[
            _buildDetailRow('Standing Order Retailers', summary.standingOrderRetailers.toString()),
            _buildDetailRow('Daily Order Retailers', summary.dailyOrderRetailers.toString()),
            _buildDetailRow('Route Sales Retailers', summary.routeSalesRetailers.toString()),
            _buildDetailRow('Hybrid Retailers', summary.hybridRetailers.toString()),
            _buildDetailRow('Morning Items', summary.morningItems.toString()),
            _buildDetailRow('Evening Items', summary.eveningItems.toString()),
            _buildDetailRow('Warning Exceptions', summary.warningExceptions.toString()),
            _buildDetailRow('Error Exceptions', summary.errorExceptions.toString()),
          ] else
            _buildDetailRow('Summary', 'Not available'),
        ]),
        const SizedBox(height: 24),
        _buildSectionTitle('WORKFLOW'),
        const SizedBox(height: 12),
        _buildWorkflowTimeline(batch),
        const SizedBox(height: 24),
        _buildSectionTitle('WORKFLOW ACTIONS'),
        const SizedBox(height: 12),
        ..._buildWorkflowActions(provider, batch),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildWorkflowTimeline(PlanningBatch batch) {
    final steps = <(String, bool, IconData)>[
      ('Generated', batch.status.index >= PlanningStatus.generated.index && batch.status != PlanningStatus.draft, Icons.auto_awesome),
      ('Reviewed', batch.status.index >= PlanningStatus.reviewed.index, Icons.rate_review),
      ('Approved', batch.status.index >= PlanningStatus.approved.index, Icons.check_circle),
    ];
    final isCancelled = batch.status == PlanningStatus.cancelled;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: isCancelled
          ? const Row(
              children: [
                Icon(Icons.cancel, color: Color(0xFFE57373)),
                SizedBox(width: 12),
                Expanded(child: Text('This batch was cancelled', style: TextStyle(color: Color(0xFFE57373), fontWeight: FontWeight.w600))),
              ],
            )
          : Row(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  _buildStepDot(steps[i].$2, steps[i].$3),
                  if (i < steps.length - 1)
                    Expanded(
                      child: Container(
                        height: 2,
                        color: steps[i].$2 && steps[i + 1].$2 ? scGreen : const Color(0xFF1A241F),
                      ),
                    ),
                ],
              ],
            ),
    );
  }

  Widget _buildStepDot(bool done, IconData icon) {
    return Container(
      width: 36,
      height: 36,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: done ? scGreen : const Color(0xFF1A241F),
        border: Border.all(color: done ? scGreen : const Color(0xFF2A362F)),
      ),
      child: Icon(icon, color: done ? const Color(0xFF0F1513) : const Color(0xFF5A6F62), size: 18),
    );
  }

  List<Widget> _buildWorkflowActions(DailySupplyPlanningProvider provider, PlanningBatch batch) {
    final actions = <Widget>[];
    final canReview = batch.status == PlanningStatus.draft || batch.status == PlanningStatus.generated;
    final canApproveRegenerate = batch.status == PlanningStatus.reviewed;
    final canCancel = batch.status == PlanningStatus.draft || batch.status == PlanningStatus.reviewed;

    void confirm(String title, String message, Future<void> Function() action) async {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          backgroundColor: scSurface,
          title: Text(title, style: const TextStyle(color: Colors.white)),
          content: Text(message, style: const TextStyle(color: Color(0xFF7A9386))),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel', style: TextStyle(color: Color(0xFF7A9386))),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              style: ElevatedButton.styleFrom(backgroundColor: scGreen),
              child: const Text('Confirm', style: TextStyle(color: Color(0xFF0F1513))),
            ),
          ],
        ),
      );
      if (confirmed != true || !mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      try {
        await action();
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text('$title successful')));
        }
      } catch (e) {
        if (mounted) {
          messenger.showSnackBar(SnackBar(content: Text('$title failed: $e')));
        }
      }
    }

    Future<void> cancelWithReason() async {
      final reason = await showDialog<String>(
        context: context,
        builder: (dialogContext) => const ReasonPromptDialog(
          title: 'Cancel Planning',
          label: 'Reason',
          submitLabel: 'Submit',
        ),
      );
      if (reason == null || reason.trim().isEmpty || !mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      try {
        await provider.cancelPlanningBatch(batch.id, reason);
        if (mounted) messenger.showSnackBar(const SnackBar(content: Text('Cancelled')));
      } catch (e) {
        if (mounted) messenger.showSnackBar(SnackBar(content: Text('Cancel failed: $e')));
      }
    }

    Future<void> rejectWithReason() async {
      final reason = await showDialog<String>(
        context: context,
        builder: (dialogContext) => const ReasonPromptDialog(
          title: 'Reject & Send Back',
          label: 'Rejection reason (optional)',
          message: 'The batch will be sent back for rework. Changes must be regenerated before re-review.',
          submitLabel: 'Reject & Send Back',
        ),
      );
      if (reason == null || !mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      try {
        await provider.regeneratePlanningBatch(batch.id, notes: reason.trim().isEmpty ? null : reason.trim());
        if (mounted) messenger.showSnackBar(const SnackBar(content: Text('Sent back for changes')));
      } catch (e) {
        if (mounted) messenger.showSnackBar(SnackBar(content: Text('Reject failed: $e')));
      }
    }

    if (canReview) {
      actions.add(_buildActionButton(
        Icons.rate_review,
        'Review Batch',
        const Color(0xFF2196F3),
        () => confirm('Review', 'Review planning batch ${batch.id}?', () => provider.reviewPlanningBatch(batch.id)),
      ));
    }
    if (canApproveRegenerate) {
      actions.add(_buildActionButton(
        Icons.check_circle,
        'Approve Batch',
        const Color(0xFF4CAF50),
        () => confirm('Approve', 'Approve planning batch ${batch.id}?', () => provider.approvePlanningBatch(batch.id)),
      ));
      actions.add(_buildActionButton(
        Icons.undo,
        'Reject / Send Back',
        const Color(0xFFFF9800),
        rejectWithReason,
      ));
    }
    if (canCancel) {
      actions.add(_buildActionButton(
        Icons.cancel_outlined,
        'Cancel Batch',
        const Color(0xFFE57373),
        cancelWithReason,
      ));
    }
    if (actions.isEmpty) {
      actions.add(const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(child: Text('No actions available for this status', style: TextStyle(color: Color(0xFF7A9386)))),
      ));
    }
    return actions;
  }

  Widget _buildActionButton(IconData icon, String label, Color color, VoidCallback onPressed) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      child: SizedBox(
        width: double.infinity,
        child: OutlinedButton.icon(
          onPressed: onPressed,
          icon: Icon(icon, color: color),
          label: Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
          style: OutlinedButton.styleFrom(
            backgroundColor: color.withValues(alpha: 0.1),
            side: BorderSide(color: color.withValues(alpha: 0.5)),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            padding: const EdgeInsets.symmetric(vertical: 14),
          ),
        ),
      ),
    );
  }

  Widget _buildManifestTab(DailySupplyPlanningProvider provider, PlanningBatch batch, DeliveryManifest? manifest) {
    if (manifest == null) {
      return Center(
        child: Text(
          provider.error?.isNotEmpty == true && provider.deliveryManifests.isEmpty
              ? 'Manifest not available: ${provider.error}'
              : 'No manifest available for this batch yet.',
          style: const TextStyle(color: Color(0xFF7A9386)),
          textAlign: TextAlign.center,
        ),
      );
    }

    final editable = batch.status == PlanningStatus.draft ||
        batch.status == PlanningStatus.generated ||
        batch.status == PlanningStatus.reviewed;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionTitle('MANIFEST'),
        const SizedBox(height: 12),
        _buildDetailCard([
          _buildDetailRow('Manifest ID', manifest.id),
          _buildDetailRow('Manifest Date', scDateOnly(manifest.manifestDate)),
          _buildDetailRow('Status', manifest.status),
          _buildDetailRow('Total Retailers', manifest.totalRetailers.toString()),
          _buildDetailRow('Total Items', manifest.totalItems.toString()),
          _buildDetailRow('Total Quantity', manifest.totalQuantity.toStringAsFixed(2)),
        ]),
        const SizedBox(height: 24),
        _buildSectionTitle('MANIFEST ITEMS (${manifest.items.length})'),
        const SizedBox(height: 12),
        if (manifest.items.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: scField,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  Text(
                    'This manifest has no items.',
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'The plan was generated with 0 retailers. Make sure retailers have a supply model '
                    '(standing_order, daily_order, route_sales or hybrid) configured for this session '
                    'and date in Klyra, then regenerate the plan to include them.',
                    style: TextStyle(color: Color(0xFF7A9386), fontSize: 13, height: 1.4),
                  ),
                ],
              ),
            ),
          )
        else
          ...manifest.items.map((item) => _buildManifestItemCard(provider, item, editable)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildManifestItemCard(DailySupplyPlanningProvider provider, ManifestItem item, bool editable) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2D24),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(Icons.production_quantity_limits, color: scGreen, size: 18),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.skuName,
                      style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.retailerName,
                      style: const TextStyle(color: Color(0xFF7A9386), fontSize: 12),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              if (editable)
                IconButton(
                  tooltip: 'Modify quantity',
                  onPressed: () => _showModifyQuantityDialog(provider, item),
                  icon: const Icon(Icons.edit, color: scGreen, size: 20),
                ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _buildItemChip('Qty', '${item.quantity.toStringAsFixed(2)} ${item.unit}'),
              _buildItemChip('Session', item.deliverySession),
              _buildItemChip('Model', item.supplyModel),
              _buildItemChip('Source', item.source),
              _buildItemChip('Status', item.status),
            ],
          ),
          if (item.modificationReason != null && item.modificationReason!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF1E2D24),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.edit_note, color: scGreen, size: 16),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Modified from ${(item.originalQuantity ?? item.quantity).toStringAsFixed(2)} to ${item.quantity.toStringAsFixed(2)} — ${item.modificationReason}',
                      style: const TextStyle(color: Color(0xFF8A9A92), fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  void _showModifyQuantityDialog(DailySupplyPlanningProvider provider, ManifestItem item) {
    final quantityController = TextEditingController(text: item.quantity.toString());
    final reasonController = TextEditingController();
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: scSurface,
        title: const Text('Modify Quantity', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${item.skuName} — ${item.retailerName}',
              style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 16),
            TextField(
              controller: quantityController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'New Quantity',
                labelStyle: const TextStyle(color: Color(0xFF7A9386)),
                filled: true,
                fillColor: scField,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: reasonController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Modification Reason',
                labelStyle: const TextStyle(color: Color(0xFF7A9386)),
                filled: true,
                fillColor: scField,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF7A9386))),
          ),
          ElevatedButton(
            onPressed: () {
              final qty = double.tryParse(quantityController.text);
              if (qty == null || qty < 0) return;
              Navigator.pop(dialogContext);
              final messenger = ScaffoldMessenger.of(context);
              provider
                  .modifyManifestItem(
                    item.manifestId,
                    item.id,
                    batchId: widget.batchId,
                    modifiedQuantity: qty,
                    modificationReason: reasonController.text.trim().isEmpty ? null : reasonController.text.trim(),
                  )
                  .then((_) {
                if (mounted) messenger.showSnackBar(const SnackBar(content: Text('Quantity updated')));
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: scGreen),
            child: const Text('Save', style: TextStyle(color: Color(0xFF0F1513))),
          ),
        ],
      ),
    );
  }

  Widget _buildItemChip(String label, String value) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: scField,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: scBorder),
      ),
      child: Text(
        '$label: $value',
        style: const TextStyle(color: Color(0xFF7A9386), fontSize: 11),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
    );
  }

  Widget _buildExceptionsTab(DailySupplyPlanningProvider provider) {
    final exceptions = provider.exceptions;
    if (exceptions.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.verified_outlined, color: Color(0xFF4CAF50), size: 40),
              const SizedBox(height: 12),
              Text(
                provider.error?.isNotEmpty == true && provider.exceptions.isEmpty
                    ? 'Exceptions not available: ${provider.error}'
                    : 'No exceptions for this batch.',
                style: const TextStyle(color: Color(0xFF7A9386), fontSize: 14),
                textAlign: TextAlign.center,
              ),
              if (provider.error?.isNotEmpty == true && provider.exceptions.isEmpty) ...[
                const SizedBox(height: 8),
                const Text(
                  'Retry after re-login if your session expired.',
                  style: TextStyle(color: Color(0xFF5A6F62), fontSize: 12),
                  textAlign: TextAlign.center,
                ),
              ],
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        _buildSectionTitle('EXCEPTIONS (${exceptions.length})'),
        const SizedBox(height: 12),
        ...exceptions.map((e) => _buildExceptionCard(provider, e)),
        const SizedBox(height: 16),
      ],
    );
  }

  Widget _buildExceptionCard(DailySupplyPlanningProvider provider, PlanningException exception) {
    final isError = exception.severity.toLowerCase() == 'error';
    final isResolved = exception.status.toLowerCase() == 'resolved';
    final color = isError ? const Color(0xFFE57373) : const Color(0xFFFFB300);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: isResolved ? const Color(0xFF4CAF50) : color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(isResolved ? Icons.check_circle_outline : (isError ? Icons.error_outline : Icons.warning_amber), color: isResolved ? const Color(0xFF4CAF50) : color, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  exception.exceptionType,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              _buildItemChip('Severity', exception.severity),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            exception.exceptionMessage,
            style: const TextStyle(color: Color(0xFF8A9A92), fontSize: 13),
          ),
          const SizedBox(height: 10),
          Text(
            '${exception.entityType}: ${exception.entityId} · ${scDateOnly(exception.createdAt)}',
            style: const TextStyle(color: Color(0xFF5A6F62), fontSize: 11),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          if (exception.resolutionNotes != null && exception.resolutionNotes!.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(
              'Resolution: ${exception.resolutionNotes}',
              style: const TextStyle(color: Color(0xFF4CAF50), fontSize: 12),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              _buildItemChip('Status', exception.status),
              const Spacer(),
              if (!isResolved)
                OutlinedButton.icon(
                  onPressed: () => _showResolveDialog(provider, exception),
                  icon: const Icon(Icons.check_circle_outline, color: scGreen, size: 18),
                  label: const Text('Resolve', style: TextStyle(color: Colors.white)),
                  style: OutlinedButton.styleFrom(
                    backgroundColor: scGreen.withValues(alpha: 0.1),
                    side: BorderSide(color: scGreen.withValues(alpha: 0.5)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                )
              else
                const Row(
                  children: [
                    Icon(Icons.check, color: Color(0xFF4CAF50), size: 16),
                    SizedBox(width: 4),
                    Text('Resolved', style: TextStyle(color: Color(0xFF4CAF50), fontSize: 12, fontWeight: FontWeight.w600)),
                  ],
                ),
            ],
          ),
        ],
      ),
    );
  }

  void _showResolveDialog(DailySupplyPlanningProvider provider, PlanningException exception) {
    final notesController = TextEditingController();
    final messenger = ScaffoldMessenger.of(context);
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        backgroundColor: scSurface,
        title: const Text('Resolve Exception', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${exception.exceptionType} — ${exception.exceptionMessage}',
              style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: notesController,
              style: const TextStyle(color: Colors.white),
              decoration: InputDecoration(
                labelText: 'Resolution Notes',
                labelStyle: const TextStyle(color: Color(0xFF7A9386)),
                filled: true,
                fillColor: scField,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel', style: TextStyle(color: Color(0xFF7A9386))),
          ),
          ElevatedButton(
            onPressed: () {
              final notes = notesController.text.trim();
              if (notes.isEmpty) return;
              Navigator.pop(dialogContext);
              provider.resolveException(exception.id, notes).then((_) {
                if (mounted) messenger.showSnackBar(const SnackBar(content: Text('Exception resolved')));
              }).catchError((e) {
                if (mounted) messenger.showSnackBar(SnackBar(content: Text('Resolve failed: $e')));
              });
            },
            style: ElevatedButton.styleFrom(backgroundColor: scGreen),
            child: const Text('Resolve', style: TextStyle(color: Color(0xFF0F1513))),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF5A6F62),
        fontSize: 12,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
      ),
    );
  }

  Widget _buildStatGrid(List<_StatData> stats) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 24) / 3;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: stats.map((s) => _buildStatCard(s.label, s.value, s.icon, s.color, cardWidth)).toList(),
        );
      },
    );
  }

  Widget _buildStatCard(String label, String value, IconData icon, Color iconColor, double width) {
    return Container(
      width: width,
      padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 8),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            label,
            style: const TextStyle(color: Color(0xFF7A9386), fontSize: 12),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(List<Widget> rows) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: rows),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 160,
            child: Text(
              label,
              style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  _StatData(this.label, this.value, this.icon, this.color);
}
