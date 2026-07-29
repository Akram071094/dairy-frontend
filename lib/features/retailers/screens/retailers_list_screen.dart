import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/retailers/providers/retailer_provider.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class RetailersListScreen extends StatefulWidget {
  const RetailersListScreen({super.key});

  @override
  State<RetailersListScreen> createState() => _RetailersListScreenState();
}

class _RetailersListScreenState extends State<RetailersListScreen> {
  final _searchCtl = TextEditingController();
  RetailerStatus? _statusFilter;
  bool _initialLoading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _initialLoading = true);
    await context.read<RetailerProvider>().loadRetailers();
    if (mounted) setState(() => _initialLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RetailerProvider>();
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(provider),
            Expanded(child: _buildBody(provider)),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: const Color(0xFF7C3AED),
        child: const Icon(Icons.add_rounded, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(RetailerProvider provider) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF7C3AED), Color(0xFF2563EB)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: AppDimensions.radiusSm,
            ),
            child: const Center(
              child: Icon(Icons.storefront_rounded, color: Colors.white, size: 22),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Retailers (${provider.totalRetailers})',
                  style: AppTypography.h3.copyWith(color: Colors.white),
                ),
                Text(
                  'Manage your retail network',
                  style: AppTypography.caption.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: AppDimensions.radiusFull,
            ),
            child: Text(
              '${provider.activeRetailers} active',
              style: AppTypography.caption.copyWith(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBody(RetailerProvider provider) {
    if (_initialLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(provider.error!, style: AppTypography.body.copyWith(color: AppColors.error)),
            const SizedBox(height: 16),
            TextButton.icon(
              onPressed: _load,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final displayed = _displayedRetailers(provider);

    if (displayed.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.storefront_outlined, size: 64, color: AppColors.textSecondary.withValues(alpha: 0.4)),
            const SizedBox(height: 16),
            Text('No retailers found', style: AppTypography.h3.copyWith(color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text(
              'Add your first retailer to get started',
              style: AppTypography.body.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          TextField(
            controller: _searchCtl,
            decoration: InputDecoration(
              hintText: 'Search retailers...',
              prefixIcon: const Icon(Icons.search_rounded, size: 20),
              suffixIcon: _searchCtl.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchCtl.clear();
                        setState(() {});
                      },
                    )
                  : null,
            ),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              _filterChip('All', null),
              const SizedBox(width: 8),
              _filterChip('Active', RetailerStatus.active),
              const SizedBox(width: 8),
              _filterChip('Inactive', RetailerStatus.inactive),
              const SizedBox(width: 8),
              _filterChip('Suspended', RetailerStatus.suspended),
            ],
          ),
          const SizedBox(height: 16),
          ...displayed.map((r) => _RetailerCard(retailer: r)),
        ],
      ),
    );
  }

  List<Retailer> _displayedRetailers(RetailerProvider provider) {
    var list = provider.retailers;
    final query = _searchCtl.text.trim().toLowerCase();
    if (query.isNotEmpty) {
      list = list.where((r) =>
        r.displayName.toLowerCase().contains(query) ||
        (r.legalName?.toLowerCase().contains(query) ?? false) ||
        (r.businessCode?.toLowerCase().contains(query) ?? false)
      ).toList();
    }
    if (_statusFilter != null) {
      list = list.where((r) => r.status == _statusFilter).toList();
    }
    return list;
  }

  Widget _filterChip(String label, RetailerStatus? status) {
    final selected = _statusFilter == status;
    return GestureDetector(
      onTap: () => setState(() => _statusFilter = selected ? null : status),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? AppColors.primary : AppColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.primary : AppColors.border),
        ),
        child: Text(
          label,
          style: AppTypography.caption.copyWith(
            color: selected ? AppColors.textOnPrimary : AppColors.textSecondary,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }
}

class _RetailerCard extends StatelessWidget {
  final Retailer retailer;

  const _RetailerCard({required this.retailer});

  Color _statusColor(RetailerStatus status) {
    switch (status) {
      case RetailerStatus.active: return AppColors.success;
      case RetailerStatus.inactive: return AppColors.textSecondary;
      case RetailerStatus.draft: return AppColors.warning;
      case RetailerStatus.suspended: return AppColors.error;
      case RetailerStatus.archived: return AppColors.textSecondary;
    }
  }

  String _statusLabel(RetailerStatus status) {
    switch (status) {
      case RetailerStatus.active: return 'Active';
      case RetailerStatus.inactive: return 'Inactive';
      case RetailerStatus.draft: return 'Draft';
      case RetailerStatus.suspended: return 'Suspended';
      case RetailerStatus.archived: return 'Archived';
    }
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(retailer.status);
    final isActive = retailer.status == RetailerStatus.active;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
        border: Border.all(color: AppColors.border),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: AppDimensions.radiusMd,
          onTap: () {
            // Navigate to retailer details
            context.push('/retailers/${retailer.id}');
          },
          child: Padding(
            padding: AppDimensions.cardPadding,
            child: Row(
              children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isActive ? AppColors.successLight : AppColors.surfaceDim,
              borderRadius: AppDimensions.radiusSm,
            ),
            child: Center(
              child: Icon(
                Icons.store_rounded,
                color: isActive ? AppColors.success : AppColors.textSecondary,
                size: 22,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  retailer.displayName,
                  style: AppTypography.bodySmall.copyWith(
                    color: AppColors.text,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                if (retailer.legalName != null && retailer.legalName != retailer.displayName) ...[
                  const SizedBox(height: 2),
                  Text(
                    retailer.legalName!,
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
                if (retailer.businessCode != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    'Code: ${retailer.businessCode}',
                    style: AppTypography.caption.copyWith(color: AppColors.textSecondary),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.15),
              borderRadius: AppDimensions.radiusSm,
            ),
            child: Text(
              _statusLabel(retailer.status),
              style: AppTypography.caption.copyWith(
                color: color,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const SizedBox(width: 4),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert, size: 20, color: AppColors.textSecondary),
            color: AppColors.surface,
            itemBuilder: (context) => [
              if (retailer.status != RetailerStatus.archived) ...[
                PopupMenuItem(
                  value: 'edit',
                  child: Row(
                    children: [
                      const Icon(Icons.edit_outlined, size: 18, color: AppColors.text),
                      const SizedBox(width: 8),
                      Text('Edit', style: AppTypography.bodySmall.copyWith(color: AppColors.text)),
                    ],
                  ),
                ),
                PopupMenuItem(
                  value: 'archive',
                  child: Row(
                    children: [
                      const Icon(Icons.delete_outline, size: 18, color: AppColors.error),
                      const SizedBox(width: 8),
                      Text('Archive (Delete)', style: AppTypography.bodySmall.copyWith(color: AppColors.error)),
                    ],
                  ),
                ),
              ],
            ],
            onSelected: (value) async {
              if (value == 'edit') {
                context.push('/retailer-form', extra: retailer);
              } else if (value == 'archive') {
                final error = await context.read<RetailerProvider>().archiveRetailer(retailer.id);
                if (error != null && context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
                } else if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Retailer archived successfully')));
                }
              }
            },
          ),
        ],
      ),
    ))));
  }
}
