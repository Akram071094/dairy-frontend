import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/delivery/models/delivery_models.dart';
import 'package:dairy_frontend/features/delivery/providers/assignment_provider.dart';

class AssignmentListScreen extends StatefulWidget {
  const AssignmentListScreen({super.key});

  @override
  State<AssignmentListScreen> createState() => _AssignmentListScreenState();
}

class _AssignmentListScreenState extends State<AssignmentListScreen> {
  String? _statusFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<AssignmentProvider>().loadAssignments();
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
          'Delivery Assignments',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF5A8066)),
            onPressed: () => context.read<AssignmentProvider>().loadAssignments(
                  status: _statusFilter,
                  refresh: true,
                ),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildAssignmentList()),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF131A17),
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F), width: 1)),
      ),
      child: Row(
        children: [
          _buildFilterChip(
            label: 'Status',
            value: _statusFilter,
            options: const ['assigned', 'accepted', 'in_progress', 'completed', 'rejected', 'cancelled'],
            onChanged: (val) {
              setState(() => _statusFilter = val);
              context.read<AssignmentProvider>().loadAssignments(status: val, refresh: true);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required String? value,
    required List<String> options,
    required ValueChanged<String?> onChanged,
  }) {
    return GestureDetector(
      onTap: () => _showFilterOptions(label, value, options, onChanged),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          color: value != null ? const Color(0xFF1E3A2C) : const Color(0xFF19251F),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: value != null ? const Color(0xFF234B36) : const Color(0xFF1A241F)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              value ?? label,
              style: TextStyle(
                color: value != null ? const Color(0xFF6EDC9E) : const Color(0xFF5A8066),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
            const SizedBox(width: 4),
            Icon(
              Icons.arrow_drop_down,
              color: value != null ? const Color(0xFF6EDC9E) : const Color(0xFF5A8066),
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  void _showFilterOptions(String label, String? current, List<String> options, ValueChanged<String?> onChanged) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A241F),
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(16))),
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('Filter by $label', style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                    if (current != null)
                      TextButton(
                        onPressed: () { onChanged(null); Navigator.pop(ctx); },
                        child: const Text('Clear', style: TextStyle(color: Color(0xFFD32F2F))),
                      ),
                  ],
                ),
              ),
              ...options.map((option) {
                final isSelected = current == option;
                return ListTile(
                  title: Text(option, style: TextStyle(color: isSelected ? const Color(0xFF6EDC9E) : Colors.white, fontWeight: isSelected ? FontWeight.bold : FontWeight.normal)),
                  trailing: isSelected ? const Icon(Icons.check, color: Color(0xFF6EDC9E)) : null,
                  onTap: () { onChanged(option); Navigator.pop(ctx); },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildAssignmentList() {
    return Consumer<AssignmentProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.assignments.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }

        if (provider.error != null && provider.assignments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                const SizedBox(height: 16),
                Text(provider.error!, style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 14), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => provider.loadAssignments(refresh: true), child: const Text('Retry')),
              ],
            ),
          );
        }

        if (provider.assignments.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.local_shipping_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text('No Assignments', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Assignments will appear here once created.', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadAssignments(status: _statusFilter, refresh: true),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.assignments.length,
            itemBuilder: (context, index) => _buildAssignmentCard(provider.assignments[index]),
          ),
        );
      },
    );
  }

  Widget _buildAssignmentCard(ManifestAssignment assignment) {
    final statusColor = _statusColor(assignment.assignmentStatus);
    final statusLabel = assignment.assignmentStatus.value.replaceAll('_', ' ').toUpperCase();

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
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
                child: Text(statusLabel, style: TextStyle(color: statusColor, fontSize: 10, fontWeight: FontWeight.bold)),
              ),
              const Spacer(),
              if (assignment.deliverySession.isNotEmpty)
                Text(assignment.deliverySession.toUpperCase(), style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Staff: ${assignment.assignedStaffName.isNotEmpty ? assignment.assignedStaffName : assignment.assignedStaffId}',
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          if (assignment.manifestDate != null)
            Text(
              'Date: ${assignment.manifestDate!.day}/${assignment.manifestDate!.month}/${assignment.manifestDate!.year}',
              style: const TextStyle(color: Color(0xFF5A8066), fontSize: 13),
            ),
          if (assignment.assignedAt != null) ...[
            const SizedBox(height: 4),
            Text(
              'Assigned: ${_formatDateTime(assignment.assignedAt!)}',
              style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12),
            ),
          ],
        ],
      ),
    );
  }

  Color _statusColor(AssignmentStatus status) {
    switch (status) {
      case AssignmentStatus.assigned:
        return const Color(0xFF5A8066);
      case AssignmentStatus.accepted:
        return const Color(0xFF4FC3F7);
      case AssignmentStatus.inProgress:
        return const Color(0xFFFFB74D);
      case AssignmentStatus.completed:
        return const Color(0xFF6EDC9E);
      case AssignmentStatus.rejected:
        return const Color(0xFFEF5350);
      case AssignmentStatus.cancelled:
        return const Color(0xFF78909C);
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
