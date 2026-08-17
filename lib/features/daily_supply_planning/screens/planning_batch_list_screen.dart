import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/daily_supply_planning/providers/daily_supply_planning_provider.dart';
import 'package:dairy_frontend/features/daily_supply_planning/screens/planning_batch_form_dialog.dart';
import 'package:dairy_frontend/features/daily_supply_planning/widgets/planning_batch_card.dart';

class PlanningBatchListScreen extends StatefulWidget {
  const PlanningBatchListScreen({super.key});

  @override
  State<PlanningBatchListScreen> createState() => _PlanningBatchListScreenState();
}

class _PlanningBatchListScreenState extends State<PlanningBatchListScreen> {
  String? _statusFilter;
  String? _sessionFilter;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<DailySupplyPlanningProvider>().loadPlanningBatches();
    });
  }

  void _showGenerateDialog() {
    showDialog(
      context: context,
      builder: (ctx) => PlanningBatchFormDialog(
        onSubmit: (date, session, notes) async {
          Navigator.of(ctx).pop();
          try {
            await context.read<DailySupplyPlanningProvider>().generateDailyManifest(
                  planningDate: date,
                  planningSession: session,
                  notes: notes,
                );
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Planning batch generated')),
              );
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Error: $e')),
              );
            }
          }
        },
      ),
    );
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
          'Daily Planning',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF5A8066)),
            onPressed: () {
              context.read<DailySupplyPlanningProvider>().loadPlanningBatches(
                    status: _statusFilter,
                    planningSession: _sessionFilter,
                  );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildBatchList()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showGenerateDialog,
        backgroundColor: const Color(0xFF0E7C66),
        icon: const Icon(Icons.add_chart, color: Colors.white),
        label: const Text(
          'Generate Plan',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
        ),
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
          Expanded(
            child: _buildFilterChip(
              label: 'Status',
              value: _statusFilter,
              options: const ['DRAFT', 'GENERATED', 'REVIEWED', 'APPROVED', 'CANCELLED'],
              onChanged: (val) {
                setState(() => _statusFilter = val);
                context.read<DailySupplyPlanningProvider>().loadPlanningBatches(
                      status: val,
                      planningSession: _sessionFilter,
                    );
              },
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _buildFilterChip(
              label: 'Session',
              value: _sessionFilter,
              options: const ['MORNING', 'EVENING'],
              onChanged: (val) {
                setState(() => _sessionFilter = val);
                context.read<DailySupplyPlanningProvider>().loadPlanningBatches(
                      status: _statusFilter,
                      planningSession: val,
                    );
              },
            ),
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
          border: Border.all(
            color: value != null ? const Color(0xFF234B36) : const Color(0xFF1A241F),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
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

  void _showFilterOptions(
    String label,
    String? current,
    List<String> options,
    ValueChanged<String?> onChanged,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1A241F),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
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
                    Text(
                      'Filter by $label',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (current != null)
                      TextButton(
                        onPressed: () {
                          onChanged(null);
                          Navigator.pop(ctx);
                        },
                        child: const Text(
                          'Clear',
                          style: TextStyle(color: Color(0xFFD32F2F)),
                        ),
                      ),
                  ],
                ),
              ),
              ...options.map((option) {
                final isSelected = current == option;
                return ListTile(
                  title: Text(
                    option,
                    style: TextStyle(
                      color: isSelected ? const Color(0xFF6EDC9E) : Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  trailing: isSelected
                      ? const Icon(Icons.check, color: Color(0xFF6EDC9E))
                      : null,
                  onTap: () {
                    onChanged(option);
                    Navigator.pop(ctx);
                  },
                );
              }),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBatchList() {
    return Consumer<DailySupplyPlanningProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.planningBatches.isEmpty) {
          return const Center(
            child: CircularProgressIndicator(color: Color(0xFF0E7C66)),
          );
        }

        if (provider.error != null && provider.planningBatches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                const SizedBox(height: 16),
                Text(
                  provider.error!,
                  style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 14),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: () => provider.loadPlanningBatches(),
                  child: const Text('Retry'),
                ),
              ],
            ),
          );
        }

        if (provider.planningBatches.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  Icons.calendar_today_rounded,
                  size: 64,
                  color: Colors.white.withValues(alpha: 0.2),
                ),
                const SizedBox(height: 16),
                Text(
                  'No Planning Batches',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.5),
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Generate a daily plan to get started.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.3),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton.icon(
                  onPressed: _showGenerateDialog,
                  icon: const Icon(Icons.add_chart),
                  label: const Text('Generate Plan'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF0E7C66),
                  ),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadPlanningBatches(
            status: _statusFilter,
            planningSession: _sessionFilter,
          ),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.planningBatches.length,
            itemBuilder: (context, index) {
              final batch = provider.planningBatches[index];
              return PlanningBatchCard(
                batch: batch,
                onTap: () {
                  context.push('/planning/${batch.id}');
                },
                onGenerateManifest: () async {
                  try {
                    await provider.generateDailyManifest(
                      planningDate: batch.planningDate,
                      planningSession: batch.planningSession,
                    );
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Manifest generated')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
                onReview: () async {
                  try {
                    await provider.reviewPlanningBatch(batch.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Batch reviewed')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
                onApprove: () async {
                  try {
                    await provider.approvePlanningBatch(batch.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Batch approved')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
                onRegenerate: () async {
                  try {
                    await provider.regeneratePlanningBatch(batch.id);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Batch regenerated')),
                      );
                    }
                  } catch (e) {
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
                onCancel: () async {
                  final reason = await _showCancelDialog();
                  if (reason != null) {
                    try {
                      await provider.cancelPlanningBatch(batch.id, reason);
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Batch cancelled')),
                        );
                      }
                    } catch (e) {
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('Error: $e')),
                        );
                      }
                    }
                  }
                },
              );
            },
          ),
        );
      },
    );
  }

  Future<String?> _showCancelDialog() async {
    final controller = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1A241F),
        title: const Text(
          'Cancel Planning',
          style: TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            hintText: 'Reason for cancellation',
            hintStyle: TextStyle(color: Colors.white38),
            border: OutlineInputBorder(),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Color(0xFF0E7C66)),
            ),
          ),
          maxLines: 3,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Back', style: TextStyle(color: Colors.white54)),
          ),
          FilledButton(
            onPressed: () {
              if (controller.text.trim().isNotEmpty) {
                Navigator.pop(ctx, controller.text.trim());
              }
            },
            style: FilledButton.styleFrom(backgroundColor: const Color(0xFFD32F2F)),
            child: const Text('Cancel Plan'),
          ),
        ],
      ),
    );
  }
}