import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/execution/models/execution_models.dart';
import 'package:dairy_frontend/features/execution/providers/execution_provider.dart';

class ExecutionListScreen extends StatefulWidget {
  const ExecutionListScreen({super.key});

  @override
  State<ExecutionListScreen> createState() => _ExecutionListScreenState();
}

class _ExecutionListScreenState extends State<ExecutionListScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ExecutionProvider>().loadMyExecution();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      appBar: AppBar(
        backgroundColor: const Color(0xFF131A17),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => context.pop(),
        ),
        title: const Text(
          'Delivery Execution',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF5A8066)),
            onPressed: () => context.read<ExecutionProvider>().loadMyExecution(),
          ),
        ],
      ),
      body: Consumer<ExecutionProvider>(
        builder: (context, provider, _) {
          if (provider.isLoading && provider.currentExecution == null) {
            return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
          }

          if (provider.error != null && provider.currentExecution == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                  const SizedBox(height: 16),
                  Text(provider.error!, style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 14), textAlign: TextAlign.center),
                  const SizedBox(height: 16),
                  FilledButton(onPressed: () => provider.loadMyExecution(), child: const Text('Retry')),
                ],
              ),
            );
          }

          if (provider.currentExecution == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.play_circle_outline_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                  const SizedBox(height: 16),
                  Text('No Active Execution', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text('Start an execution from an approved planning batch.', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () => provider.loadMyExecution(),
            color: const Color(0xFF0E7C66),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _buildExecutionHeader(provider),
                if (provider.summary != null) ...[
                  const SizedBox(height: 16),
                  _buildSummaryCard(provider.summary!),
                ],
                if (provider.visits.isNotEmpty) ...[
                  const SizedBox(height: 16),
                  const Text('Visits', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  ...provider.visits.map((v) => _buildVisitCard(v)),
                ],
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildExecutionHeader(ExecutionProvider provider) {
    final execution = provider.currentExecution!;
    final statusColor = _statusColor(execution.status);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A241F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
                child: Text(execution.status.value.toUpperCase(), style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              if (execution.deliverySession.isNotEmpty)
                Text(execution.deliverySession.toUpperCase(), style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          if (execution.driverName.isNotEmpty)
            Text('Driver: ${execution.driverName}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
          if (execution.manifestDate != null) ...[
            const SizedBox(height: 4),
            Text(
              'Date: ${execution.manifestDate!.day}/${execution.manifestDate!.month}/${execution.manifestDate!.year}',
              style: const TextStyle(color: Color(0xFF5A8066), fontSize: 13),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryCard(ExecutionSummary summary) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A241F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Summary', style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          Row(
            children: [
              _summaryStat('Visits', '${summary.completedVisits}/${summary.totalVisits}'),
              _summaryStat('Delivered', summary.totalDelivered.toStringAsFixed(1)),
              _summaryStat('Collected', summary.totalCollected.toStringAsFixed(1)),
              _summaryStat('Returns', '${summary.totalReturns}'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _summaryStat(String label, String value) {
    return Expanded(
      child: Column(
        children: [
          Text(value, style: const TextStyle(color: Color(0xFF6EDC9E), fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11)),
        ],
      ),
    );
  }

  Widget _buildVisitCard(ExecutionVisit visit) {
    final statusColor = _visitStatusColor(visit.status);
    final statusLabel = visit.status.value.replaceAll('_', ' ').toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFF1A241F)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: const Color(0xFF1E3A2C), borderRadius: BorderRadius.circular(8)),
            child: Center(
              child: Text('${visit.visitOrder}', style: const TextStyle(color: Color(0xFF6EDC9E), fontWeight: FontWeight.bold, fontSize: 14)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(visit.retailerName.isNotEmpty ? visit.retailerName : 'Retailer', style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${visit.itemCount} items',
                  style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(color: statusColor.withValues(alpha: 0.15), borderRadius: BorderRadius.circular(6)),
            child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 9, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  Color _statusColor(ExecutionStatus status) {
    switch (status) {
      case ExecutionStatus.pending:
        return const Color(0xFF5A8066);
      case ExecutionStatus.inProgress:
        return const Color(0xFFFFB74D);
      case ExecutionStatus.completed:
        return const Color(0xFF6EDC9E);
      case ExecutionStatus.cancelled:
        return const Color(0xFF78909C);
    }
  }

  Color _visitStatusColor(VisitStatus status) {
    switch (status) {
      case VisitStatus.pending:
        return const Color(0xFF5A8066);
      case VisitStatus.inProgress:
        return const Color(0xFFFFB74D);
      case VisitStatus.completed:
        return const Color(0xFF6EDC9E);
      case VisitStatus.skipped:
        return const Color(0xFF78909C);
    }
  }
}
