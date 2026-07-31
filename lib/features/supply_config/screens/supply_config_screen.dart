import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/features/supply_config/providers/supply_config_provider.dart';
import 'package:dairy_frontend/features/supply_config/models/supply_config_models.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_config_form_dialog.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/standing_order_form_dialog.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/daily_order_form_dialog.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/reason_dialog.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';

class SupplyConfigScreen extends StatelessWidget {
  final String retailerId;
  final String retailerName;

  const SupplyConfigScreen({
    super.key,
    required this.retailerId,
    required this.retailerName,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, retailerName),
            Expanded(child: SupplyConfigTab(retailerId: retailerId)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => Navigator.of(context).pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: scSurface,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(Icons.arrow_back, color: Color(0xFF7A9386), size: 18),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name,
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const Text('Supply Configuration',
                    style: TextStyle(color: Color(0xFF7A9386), fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SupplyConfigTab extends StatefulWidget {
  final String retailerId;

  const SupplyConfigTab({super.key, required this.retailerId});

  @override
  State<SupplyConfigTab> createState() => _SupplyConfigTabState();
}

class _SupplyConfigTabState extends State<SupplyConfigTab> {
  int _tab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final provider = context.read<SupplyConfigProvider>();
      provider.loadAll(widget.retailerId);
      final productProvider = context.read<ProductProvider>();
      if (productProvider.skus.isEmpty) productProvider.loadProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    context.watch<ProductProvider>();
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Color(0xFF1A241F))),
          ),
          child: Row(
            children: [
              _tabButton('Overview', 0),
              _tabButton('Standing Orders', 1),
              _tabButton('Daily Orders', 2),
              _tabButton('History', 3),
            ],
          ),
        ),
        Expanded(child: _buildTabBody(_tab)),
      ],
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _tab == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _tab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: selected ? scGreen : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? scGreen : const Color(0xFF5A6F62),
              fontSize: 12,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabBody(int tab) {
    final provider = context.watch<SupplyConfigProvider>();
    if (provider.isLoading && provider.configuration == null &&
        provider.standingOrders.isEmpty && provider.dailyOrders.isEmpty && provider.history.isEmpty) {
      return const Center(child: CircularProgressIndicator(color: scGreen));
    }
    if (provider.error != null && provider.configuration == null &&
        provider.standingOrders.isEmpty && provider.dailyOrders.isEmpty && provider.history.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, color: Color(0xFFE57373), size: 40),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                provider.error ?? 'Failed to load',
                textAlign: TextAlign.center,
                style: const TextStyle(color: Color(0xFFE57373), fontSize: 14),
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: () => provider.loadAll(widget.retailerId),
                style: ElevatedButton.styleFrom(
                  backgroundColor: scGreen,
                  foregroundColor: const Color(0xFF0F1513),
                ),
                child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      );
    }
    switch (tab) {
      case 1:
        return _buildStandingOrdersTab(provider);
      case 2:
        return _buildDailyOrdersTab(provider);
      case 3:
        return _buildHistoryTab(provider);
      default:
        return _buildOverviewTab(provider);
    }
  }

  // -------------------------------------------------------------------------
  // Overview
  // -------------------------------------------------------------------------

  Widget _buildOverviewTab(SupplyConfigProvider provider) {
    final config = provider.configuration;
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Supply Configuration',
                style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            if (config != null)
              GestureDetector(
                onTap: () => _showConfigForm(provider, config),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: scGreen.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.edit_outlined, size: 16, color: scGreen),
                      SizedBox(width: 6),
                      Text('Edit',
                          style: TextStyle(color: scGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 16),
        if (config == null)
          _buildEmptyState(
            icon: Icons.settings_suggest_outlined,
            title: 'No supply configuration yet',
            subtitle: 'Set up how this retailer receives supplies.',
            actionLabel: 'Create Configuration',
            onAction: () => _showConfigForm(provider, null),
          )
        else
          Container(
            padding: const EdgeInsets.all(20),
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
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: _modelColor(config.supplyModel).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        config.supplyModel.name.split(RegExp(r'(?=[A-Z])')).join(' ').toUpperCase(),
                        style: TextStyle(
                          color: _modelColor(config.supplyModel),
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const Spacer(),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(
                        color: (config.isActive ? scGreen : scError).withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        config.isActive ? 'ACTIVE' : 'INACTIVE',
                        style: TextStyle(
                          color: config.isActive ? scGreen : scError,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _infoRow('Effective From', _fmtDate(config.effectiveFrom)),
                _infoRow('Effective To', config.effectiveTo != null ? _fmtDate(config.effectiveTo) : 'Ongoing'),
                if (config.notes != null && config.notes!.isNotEmpty) _infoRow('Notes', config.notes!),
                _infoRow('Version', 'v${config.version}'),
              ],
            ),
          ),
        const SizedBox(height: 24),
        const Text('Help',
            style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
        const SizedBox(height: 12),
        _buildHelpCard(
          icon: Icons.event_repeat,
          title: 'Standing Orders',
          subtitle: 'Recurring deliveries on fixed days. Add schedules and manage suspensions.',
        ),
        const SizedBox(height: 12),
        _buildHelpCard(
          icon: Icons.local_shipping_outlined,
          title: 'Daily Orders',
          subtitle: 'One-off orders for a specific date. Create and confirm before delivery.',
        ),
      ],
    );
  }

  Future<void> _showConfigForm(SupplyConfigProvider provider, SupplyConfiguration? config) async {
    final result = await showDialog<SupplyConfigurationCreateRequest>(
      context: context,
      builder: (ctx) => SupplyConfigFormDialog(configuration: config),
    );
    if (result == null || !mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    final error = config == null
        ? await provider.createConfiguration(result)
        : await provider.updateConfiguration({
            'supply_model': result.supplyModel.value,
            if (result.effectiveTo != null)
              'effective_to': scDateOnly(result.effectiveTo!),
            if (result.notes != null && result.notes!.isNotEmpty) 'notes': result.notes,
          });
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(
        error == null
            ? (config == null ? 'Supply configuration created successfully' : 'Supply configuration updated successfully')
            : error,
        style: const TextStyle(color: Color(0xFF0F1513)),
      ),
    ));
  }

  // -------------------------------------------------------------------------
  // Standing Orders
  // -------------------------------------------------------------------------

  Widget _buildStandingOrdersTab(SupplyConfigProvider provider) {
    final orders = provider.standingOrders;
    if (orders.isEmpty) {
      return _buildEmptyState(
        icon: Icons.event_repeat,
        title: 'No standing orders',
        subtitle: 'Create a recurring delivery schedule for this retailer.',
        actionLabel: 'New Standing Order',
        onAction: () => _showStandingOrderForm(provider, null),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${orders.length} schedule(s)',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            GestureDetector(
              onTap: () => _showStandingOrderForm(provider, null),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, size: 16, color: scGreen),
                    SizedBox(width: 6),
                    Text('New Order',
                        style: TextStyle(color: scGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...orders.map((o) => _buildStandingOrderCard(provider, o)),
      ],
    );
  }

  Widget _buildStandingOrderCard(SupplyConfigProvider provider, StandingOrder order) {
    final suspended = order.isSuspended || order.status == ScheduleStatus.suspended;
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: suspended ? scError.withValues(alpha: 0.4) : scBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(order.scheduleName,
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: (suspended ? scError : scGreen).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  suspended ? 'SUSPENDED' : order.status.name.toUpperCase(),
                  style: TextStyle(
                    color: suspended ? scError : scGreen,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF5A6F62), size: 20),
                color: const Color(0xFF1A241F),
                onSelected: (val) async {
                  switch (val) {
                    case 'edit':
                      await _showStandingOrderForm(provider, order);
                    case 'suspend':
                      await _suspendOrder(provider, order);
                    case 'resume':
                      await _resumeOrder(provider, order);
                    case 'delete':
                      await _deleteOrder(provider, order);
                  }
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
                  if (!suspended)
                    const PopupMenuItem(value: 'suspend', child: Text('Suspend', style: TextStyle(color: scGold))),
                  if (suspended)
                    const PopupMenuItem(value: 'resume', child: Text('Resume', style: TextStyle(color: scGreen))),
                  const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: scError))),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              const Icon(Icons.schedule, color: scSubtext, size: 14),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${order.deliverySession.name.toUpperCase()} | ${order.deliveryDaysLabel}',
                  style: const TextStyle(color: scSubtext, fontSize: 13),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            '${_fmtDate(order.effectiveFrom)}${order.effectiveTo != null ? ' → ${_fmtDate(order.effectiveTo)}' : ' → Ongoing'}',
            style: const TextStyle(color: scSubtext, fontSize: 13),
          ),
          if (order.specialNotes != null && order.specialNotes!.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(order.specialNotes!,
                style: const TextStyle(color: scSubtext, fontSize: 12), overflow: TextOverflow.ellipsis),
          ],
          const SizedBox(height: 10),
          ...order.lines.map((line) => Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 6, color: scGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_skuName(line.skuId)} — ${_fmtQty(line.quantity)} ${line.unit.name}',
                    style: const TextStyle(color: Color(0xFFC8D6CE), fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Text(line.deliverySession.name.toUpperCase(),
                    style: const TextStyle(color: scSubtext, fontSize: 11)),
              ],
            ),
          )),
        ],
      ),
    );
  }

  Future<void> _showStandingOrderForm(SupplyConfigProvider provider, StandingOrder? order) async {
    final result = await showDialog<StandingOrderCreateRequest>(
      context: context,
      builder: (ctx) => StandingOrderFormDialog(order: order),
    );
    if (result == null || !mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    final error = order == null
        ? await provider.createStandingOrder(result)
        : await provider.updateStandingOrder(order.id, {
            'schedule_name': result.scheduleName,
            'delivery_days': result.deliveryDays.join(','),
            if (result.effectiveTo != null) 'effective_to': scDateOnly(result.effectiveTo!),
            if (result.specialNotes != null && result.specialNotes!.isNotEmpty)
              'special_notes': result.specialNotes,
            'lines': result.lines.map((l) => {
              'sku_id': l.skuId,
              'quantity': l.quantity,
              'unit': l.unit.value,
              'delivery_session': l.deliverySession.value,
            }).toList(),
          });
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(
        error == null
            ? (order == null ? 'Standing order created successfully' : 'Standing order updated successfully')
            : error,
        style: const TextStyle(color: Color(0xFF0F1513)),
      ),
    ));
  }

  Future<void> _suspendOrder(SupplyConfigProvider provider, StandingOrder order) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => const ReasonDialog(
        title: 'Suspend Standing Order',
        label: 'Suspension Reason',
        hint: 'Why is this schedule being suspended?',
        actionLabel: 'Suspend',
      ),
    );
    if (reason == null || !mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    final error = await provider.suspendStandingOrder(order.id, reason);
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(error == null ? 'Standing order suspended' : error,
          style: const TextStyle(color: Color(0xFF0F1513))),
    ));
  }

  Future<void> _resumeOrder(SupplyConfigProvider provider, StandingOrder order) async {
    final scaffold = ScaffoldMessenger.of(context);
    final error = await provider.resumeStandingOrder(order.id);
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(error == null ? 'Standing order resumed' : error,
          style: const TextStyle(color: Color(0xFF0F1513))),
    ));
  }

  Future<void> _deleteOrder(SupplyConfigProvider provider, StandingOrder order) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: scSurface,
        title: const Text('Delete Standing Order', style: TextStyle(color: Colors.white, fontSize: 18)),
        content: Text(
          'Delete "${order.scheduleName}"? This cannot be undone.',
          style: const TextStyle(color: scSubtext),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: const Text('Cancel', style: TextStyle(color: scSubtext)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: const Text('Delete', style: TextStyle(color: scError)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    final error = await provider.deleteStandingOrder(order.id);
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(error == null ? 'Standing order deleted' : error,
          style: const TextStyle(color: Color(0xFF0F1513))),
    ));
  }

  // -------------------------------------------------------------------------
  // Daily Orders
  // -------------------------------------------------------------------------

  Widget _buildDailyOrdersTab(SupplyConfigProvider provider) {
    final orders = provider.dailyOrders;
    if (orders.isEmpty) {
      return _buildEmptyState(
        icon: Icons.local_shipping_outlined,
        title: 'No daily orders',
        subtitle: 'Create a one-off order for a specific date.',
        actionLabel: 'New Daily Order',
        onAction: () => _showDailyOrderForm(provider),
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('${orders.length} order(s)',
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            GestureDetector(
              onTap: () => _showDailyOrderForm(provider),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: scGreen.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, size: 16, color: scGreen),
                    SizedBox(width: 6),
                    Text('New Order',
                        style: TextStyle(color: scGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...orders.map((o) => _buildDailyOrderCard(provider, o)),
      ],
    );
  }

  Widget _buildDailyOrderCard(SupplyConfigProvider provider, DailyOrder order) {
    final statusColor = _orderStatusColor(order.status);
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: scSurface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  order.orderDate != null ? _fmtDate(order.orderDate) : '—',
                  style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  order.status.name.toUpperCase(),
                  style: TextStyle(color: statusColor, fontSize: 11, fontWeight: FontWeight.w600),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Source: ${order.source.name.split('_').join(' ').toUpperCase()}',
            style: const TextStyle(color: scSubtext, fontSize: 13),
          ),
          if (order.notes != null && order.notes!.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text(order.notes!, style: const TextStyle(color: scSubtext, fontSize: 12)),
          ],
          const SizedBox(height: 10),
          ...order.lines.map((line) => Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Row(
              children: [
                const Icon(Icons.circle, size: 6, color: scGreen),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${_skuName(line.skuId)} — ${_fmtQty(line.quantity)} ${line.unit.name}',
                    style: const TextStyle(color: Color(0xFFC8D6CE), fontSize: 13),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          )),
          if (order.status == DailyOrderStatus.draft) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                _actionChip(
                  label: 'Confirm',
                  color: scGreen,
                  icon: Icons.check_circle_outline,
                  onTap: () => _confirmOrder(provider, order),
                ),
                const SizedBox(width: 8),
                _actionChip(
                  label: 'Cancel',
                  color: scError,
                  icon: Icons.cancel_outlined,
                  onTap: () => _cancelOrder(provider, order),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _showDailyOrderForm(SupplyConfigProvider provider) async {
    final result = await showDialog<DailyOrderCreateRequest>(
      context: context,
      builder: (ctx) => const DailyOrderFormDialog(),
    );
    if (result == null || !mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    final error = await provider.createDailyOrder(result);
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(error == null ? 'Daily order created successfully' : error,
          style: const TextStyle(color: Color(0xFF0F1513))),
    ));
  }

  Future<void> _confirmOrder(SupplyConfigProvider provider, DailyOrder order) async {
    final scaffold = ScaffoldMessenger.of(context);
    final error = await provider.confirmDailyOrder(order.id);
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(error == null ? 'Daily order confirmed' : error,
          style: const TextStyle(color: Color(0xFF0F1513))),
    ));
  }

  Future<void> _cancelOrder(SupplyConfigProvider provider, DailyOrder order) async {
    final reason = await showDialog<String>(
      context: context,
      builder: (ctx) => const ReasonDialog(
        title: 'Cancel Daily Order',
        label: 'Cancellation Reason',
        hint: 'Why is this order being cancelled?',
        actionLabel: 'Cancel',
      ),
    );
    if (reason == null || !mounted) return;
    final scaffold = ScaffoldMessenger.of(context);
    final error = await provider.cancelDailyOrder(order.id, reason);
    scaffold.showSnackBar(SnackBar(
      backgroundColor: error == null ? scGreen : scError,
      content: Text(error == null ? 'Daily order cancelled' : error,
          style: const TextStyle(color: Color(0xFF0F1513))),
    ));
  }

  // -------------------------------------------------------------------------
  // History
  // -------------------------------------------------------------------------

  Widget _buildHistoryTab(SupplyConfigProvider provider) {
    final history = provider.history;
    if (history.isEmpty) {
      return _buildEmptyState(
        icon: Icons.history,
        title: 'No history yet',
        subtitle: 'Changes to supply configuration will appear here.',
      );
    }
    return ListView(
      padding: const EdgeInsets.all(20),
      children: history.map((h) => Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: scSurface,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: scGreen.withValues(alpha: 0.12),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.swap_horiz, color: scGreen, size: 18),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    h.changeType.name.split('_').join(' ').toUpperCase(),
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(h.summary,
                      style: const TextStyle(color: Color(0xFFC8D6CE), fontSize: 13),
                      overflow: TextOverflow.ellipsis),
                  if (h.changeReason != null && h.changeReason!.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(h.changeReason!,
                        style: const TextStyle(color: scSubtext, fontSize: 12)),
                  ],
                  const SizedBox(height: 6),
                  Text(
                    h.changedAt != null ? _fmtDateTime(h.changedAt!) : '',
                    style: const TextStyle(color: scSubtext, fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      )).toList(),
    );
  }

  // -------------------------------------------------------------------------
  // Shared builders
  // -------------------------------------------------------------------------

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: scMuted.withValues(alpha: 0.5)),
            const SizedBox(height: 16),
            Text(title,
                style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
                textAlign: TextAlign.center),
            const SizedBox(height: 8),
            Text(subtitle,
                style: const TextStyle(color: scSubtext, fontSize: 13), textAlign: TextAlign.center),
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              SizedBox(
                height: 46,
                child: ElevatedButton.icon(
                  onPressed: onAction,
                  icon: const Icon(Icons.add, size: 18, color: Color(0xFF0F1513)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: scGreen,
                    foregroundColor: const Color(0xFF0F1513),
                  ),
                  label: Text(actionLabel, style: const TextStyle(fontWeight: FontWeight.bold)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildHelpCard({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF101613),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: scGreen, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(subtitle, style: const TextStyle(color: scSubtext, fontSize: 12)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionChip({
    required String label,
    required Color color,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(icon, size: 14, color: color),
            const SizedBox(width: 6),
            Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(label,
                style: const TextStyle(color: scSubtext, fontSize: 13),
                overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value,
                style: const TextStyle(color: Colors.white, fontSize: 14),
                overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // Helpers
  // -------------------------------------------------------------------------

  String _skuName(String skuId) {
    final skus = context.read<ProductProvider>().skus;
    return skus.where((s) => s.id == skuId).firstOrNull?.displayName ?? skuId.substring(0, 8);
  }

  Color _modelColor(SupplyModel model) {
    switch (model) {
      case SupplyModel.standingOrder:
        return scGreen;
      case SupplyModel.dailyOrder:
        return scGold;
      case SupplyModel.routeSales:
        return const Color(0xFF5BA8F5);
      case SupplyModel.hybrid:
        return const Color(0xFFC77DFF);
    }
  }

  Color _orderStatusColor(DailyOrderStatus status) {
    switch (status) {
      case DailyOrderStatus.draft:
        return scSubtext;
      case DailyOrderStatus.confirmed:
        return scGreen;
      case DailyOrderStatus.delivered:
        return const Color(0xFF5BA8F5);
      case DailyOrderStatus.cancelled:
        return scError;
    }
  }

  String _fmtDate(DateTime? d) {
    if (d == null) return '—';
    return scDateOnly(d);
  }

  String _fmtDateTime(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '${scDateOnly(d)} $h:$m';
  }

  String _fmtQty(double q) {
    return q == q.roundToDouble() ? q.toStringAsFixed(0) : q.toString();
  }
}
