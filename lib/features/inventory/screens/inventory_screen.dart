import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/inventory/models/inventory_models.dart';
import 'package:dairy_frontend/features/inventory/providers/inventory_provider.dart';

class InventoryScreen extends StatefulWidget {
  const InventoryScreen({super.key});

  @override
  State<InventoryScreen> createState() => _InventoryScreenState();
}

class _InventoryScreenState extends State<InventoryScreen> {
  bool _showLowStock = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<InventoryProvider>();
      provider.loadInventory();
      provider.loadSummary();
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
          'Inventory Management',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF5A8066)),
            onPressed: () {
              context.read<InventoryProvider>().loadInventory(lowStock: _showLowStock ? true : null, refresh: true);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildFilterBar(),
          Expanded(child: _buildInventoryList()),
        ],
      ),
    );
  }

  Widget _buildFilterBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF131A17),
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F), width: 1)),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () {
              setState(() => _showLowStock = !_showLowStock);
              context.read<InventoryProvider>().loadInventory(lowStock: _showLowStock ? true : null, refresh: true);
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: _showLowStock ? const Color(0xFF3E2723) : const Color(0xFF19251F),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: _showLowStock ? const Color(0xFF6D4C41) : const Color(0xFF1A241F)),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.warning_amber_rounded, size: 14, color: _showLowStock ? const Color(0xFFFFB74D) : const Color(0xFF5A8066)),
                  const SizedBox(width: 6),
                  Text(
                    'Low Stock',
                    style: TextStyle(
                      color: _showLowStock ? const Color(0xFFFFB74D) : const Color(0xFF5A8066),
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const Spacer(),
          Consumer<InventoryProvider>(
            builder: (context, provider, _) {
              if (provider.summary != null) {
                return Text(
                  '${provider.summary!.totalSkus} SKUs',
                  style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12),
                );
              }
              return const SizedBox.shrink();
            },
          ),
        ],
      ),
    );
  }

  Widget _buildInventoryList() {
    return Consumer<InventoryProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.items.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }

        if (provider.error != null && provider.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                const SizedBox(height: 16),
                Text(provider.error!, style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 14), textAlign: TextAlign.center),
                const SizedBox(height: 16),
                FilledButton(onPressed: () => provider.loadInventory(refresh: true), child: const Text('Retry')),
              ],
            ),
          );
        }

        if (provider.items.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.inventory_2_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text('No Inventory', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Stock items will appear here.', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadInventory(lowStock: _showLowStock ? true : null, refresh: true),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.items.length,
            itemBuilder: (context, index) => _buildInventoryCard(provider.items[index]),
          ),
        );
      },
    );
  }

  Widget _buildInventoryCard(Inventory item) {
    final isLowStock = item.availableQuantity <= 10;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: isLowStock ? const Color(0xFF6D4C41) : const Color(0xFF1A241F)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.skuName.isNotEmpty ? item.skuName : item.skuCode,
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600),
                ),
              ),
              if (isLowStock)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(color: const Color(0xFFEF5350).withValues(alpha: 0.15), borderRadius: BorderRadius.circular(4)),
                  child: const Text('LOW', style: TextStyle(color: Color(0xFFEF5350), fontSize: 9, fontWeight: FontWeight.bold)),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(item.skuCode, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12)),
          const SizedBox(height: 10),
          Row(
            children: [
              _qtyStat('Available', item.availableQuantity.toStringAsFixed(0), item.unit),
              _qtyStat('Reserved', item.reservedQuantity.toStringAsFixed(0), item.unit),
              _qtyStat('Total', item.totalQuantity.toStringAsFixed(0), item.unit),
            ],
          ),
        ],
      ),
    );
  }

  Widget _qtyStat(String label, String value, String unit) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value $unit', style: const TextStyle(color: Color(0xFF6EDC9E), fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 10)),
        ],
      ),
    );
  }
}
