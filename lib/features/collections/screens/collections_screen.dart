import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/collections/models/collection_models.dart';
import 'package:dairy_frontend/features/collections/providers/collection_provider.dart';

class CollectionsScreen extends StatefulWidget {
  const CollectionsScreen({super.key});

  @override
  State<CollectionsScreen> createState() => _CollectionsScreenState();
}

class _CollectionsScreenState extends State<CollectionsScreen> {
  String? _activeTab;

  @override
  void initState() {
    super.initState();
    _activeTab = 'collections';
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<CollectionProvider>().loadCollections();
    });
  }

  void _switchTab(String tab) {
    setState(() => _activeTab = tab);
    final provider = context.read<CollectionProvider>();
    switch (tab) {
      case 'collections':
        provider.loadCollections();
        break;
      case 'exceptions':
        provider.loadExceptions();
        break;
      case 'outstanding':
        provider.loadOutstandingSummary();
        break;
    }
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
          'Collections & Payments',
          style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Color(0xFF5A8066)),
            onPressed: () => _switchTab(_activeTab!),
          ),
        ],
      ),
      body: Column(
        children: [
          _buildTabBar(),
          Expanded(child: _buildContent()),
        ],
      ),
    );
  }

  Widget _buildTabBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: const BoxDecoration(
        color: Color(0xFF131A17),
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F), width: 1)),
      ),
      child: Row(
        children: [
          _tabButton('Collections', 'collections'),
          const SizedBox(width: 8),
          _tabButton('Exceptions', 'exceptions'),
          const SizedBox(width: 8),
          _tabButton('Outstanding', 'outstanding'),
        ],
      ),
    );
  }

  Widget _tabButton(String label, String tab) {
    final isActive = _activeTab == tab;
    return GestureDetector(
      onTap: () => _switchTab(tab),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: isActive ? const Color(0xFF1E3A2C) : const Color(0xFF19251F),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: isActive ? const Color(0xFF234B36) : const Color(0xFF1A241F)),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: isActive ? const Color(0xFF6EDC9E) : const Color(0xFF5A8066),
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_activeTab) {
      case 'exceptions':
        return _buildExceptionsList();
      case 'outstanding':
        return _buildOutstandingList();
      default:
        return _buildCollectionsList();
    }
  }

  Widget _buildCollectionsList() {
    return Consumer<CollectionProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.collections.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.error != null && provider.collections.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, size: 48, color: Color(0xFFD32F2F)),
                const SizedBox(height: 16),
                Text(provider.error!, style: const TextStyle(color: Color(0xFFD32F2F), fontSize: 14), textAlign: TextAlign.center),
              ],
            ),
          );
        }
        if (provider.collections.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.payments_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text('No Collections', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
                const SizedBox(height: 8),
                Text('Collections will appear here.', style: TextStyle(color: Colors.white.withValues(alpha: 0.3), fontSize: 14)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadCollections(),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.collections.length,
            itemBuilder: (context, index) => _buildCollectionCard(provider.collections[index]),
          ),
        );
      },
    );
  }

  Widget _buildCollectionCard(Collection collection) {
    final statusColor = _collectionStatusColor(collection.status);
    final statusLabel = (collection.status?.value ?? 'pending').toUpperCase();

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
              if (collection.paymentMethod != null)
                Text(collection.paymentMethod!.value.toUpperCase(), style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Rs. ${collection.amount.toStringAsFixed(2)}',
            style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          if (collection.retailerId.isNotEmpty) ...[
            const SizedBox(height: 4),
            Text('Retailer: ${collection.retailerId}', style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12)),
          ],
          if (collection.collectedAt != null) ...[
            const SizedBox(height: 4),
            Text('Collected: ${_formatDateTime(collection.collectedAt!)}', style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _buildExceptionsList() {
    return Consumer<CollectionProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.exceptions.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.exceptions.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle_outline_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text('No Exceptions', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadExceptions(),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.exceptions.length,
            itemBuilder: (context, index) => _buildExceptionCard(provider.exceptions[index]),
          ),
        );
      },
    );
  }

  Widget _buildExceptionCard(CollectionException exception) {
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
                decoration: BoxDecoration(
                  color: const Color(0xFFEF5350).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  (exception.exceptionType?.value ?? 'unknown').toUpperCase(),
                  style: const TextStyle(color: Color(0xFFEF5350), fontSize: 10, fontWeight: FontWeight.bold),
                ),
              ),
              const Spacer(),
              Text(exception.status.toUpperCase(), style: const TextStyle(color: Color(0xFF5A8066), fontSize: 11)),
            ],
          ),
          const SizedBox(height: 12),
          Text(exception.description, style: const TextStyle(color: Colors.white, fontSize: 13)),
          if (exception.amount > 0) ...[
            const SizedBox(height: 4),
            Text('Amount: Rs. ${exception.amount.toStringAsFixed(2)}', style: const TextStyle(color: Color(0xFF5A8066), fontSize: 12)),
          ],
        ],
      ),
    );
  }

  Widget _buildOutstandingList() {
    return Consumer<CollectionProvider>(
      builder: (context, provider, _) {
        if (provider.isLoading && provider.outstandingSummary.isEmpty) {
          return const Center(child: CircularProgressIndicator(color: Color(0xFF0E7C66)));
        }
        if (provider.outstandingSummary.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_balance_wallet_rounded, size: 64, color: Colors.white.withValues(alpha: 0.2)),
                const SizedBox(height: 16),
                Text('No Outstanding', style: TextStyle(color: Colors.white.withValues(alpha: 0.5), fontSize: 18, fontWeight: FontWeight.w600)),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => provider.loadOutstandingSummary(),
          color: const Color(0xFF0E7C66),
          child: ListView.builder(
            padding: const EdgeInsets.only(top: 8, bottom: 80),
            itemCount: provider.outstandingSummary.length,
            itemBuilder: (context, index) {
              final o = provider.outstandingSummary[index];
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
                    Text('Retailer: ${o.retailerId}', style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        _statItem('Outstanding', 'Rs. ${o.outstandingAmount.toStringAsFixed(0)}'),
                        _statItem('Overdue', 'Rs. ${o.overdueAmount.toStringAsFixed(0)}'),
                        _statItem('Credit', 'Rs. ${o.availableCredit.toStringAsFixed(0)}'),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _statItem(String label, String value) {
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: const TextStyle(color: Color(0xFF6EDC9E), fontSize: 14, fontWeight: FontWeight.bold)),
          const SizedBox(height: 2),
          Text(label, style: const TextStyle(color: Color(0xFF5A8066), fontSize: 10)),
        ],
      ),
    );
  }

  Color _collectionStatusColor(CollectionStatus? status) {
    switch (status) {
      case CollectionStatus.completed:
        return const Color(0xFF6EDC9E);
      case CollectionStatus.pending:
        return const Color(0xFFFFB74D);
      case CollectionStatus.verified:
        return const Color(0xFF4FC3F7);
      case CollectionStatus.cancelled:
        return const Color(0xFFEF5350);
      case null:
        return const Color(0xFF5A8066);
    }
  }

  String _formatDateTime(DateTime dt) {
    return '${dt.day}/${dt.month}/${dt.year} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';
  }
}
