import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/retailers/providers/retailer_provider.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';
import 'package:dairy_frontend/features/retailers/screens/widgets/contact_form_dialog.dart';
import 'package:dairy_frontend/features/retailers/screens/widgets/address_form_dialog.dart';
import 'package:dairy_frontend/features/retailers/screens/widgets/credit_profile_form_dialog.dart';
import 'package:dairy_frontend/features/retailers/screens/widgets/delivery_preferences_form_dialog.dart';
import 'package:dairy_frontend/features/retailers/screens/widgets/collection_preferences_form_dialog.dart';
import 'package:dairy_frontend/features/supply_config/screens/supply_config_screen.dart';

class RetailerDetailsScreen extends StatefulWidget {
  final String retailerId;
  const RetailerDetailsScreen({super.key, required this.retailerId});

  @override
  State<RetailerDetailsScreen> createState() => _RetailerDetailsScreenState();
}

class _RetailerDetailsScreenState extends State<RetailerDetailsScreen> {
  int _currentTab = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<RetailerProvider>().loadWorkspace(widget.retailerId);
    });
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<RetailerProvider>();
    final ws = provider.workspace;

    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(context, provider, ws),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              decoration: const BoxDecoration(
                border: Border(bottom: BorderSide(color: Color(0xFF1A241F))),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _tabButton('Overview & Credit', 0),
                    const SizedBox(width: 4),
                    _tabButton('Contacts', 1),
                    const SizedBox(width: 4),
                    _tabButton('Addresses', 2),
                    const SizedBox(width: 4),
                    _tabButton('Preferences', 3),
                    const SizedBox(width: 4),
                    _tabButton('Supply', 4),
                  ],
                ),
              ),
            ),
            Expanded(
              child: ws == null
                ? (provider.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.error_outline, color: Color(0xFFE57373), size: 40),
                            const SizedBox(height: 12),
                            Text(
                              provider.error ?? 'Failed to load workspace',
                              style: const TextStyle(color: Color(0xFFE57373), fontSize: 14),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 44,
                              child: ElevatedButton(
                                onPressed: () => context.read<RetailerProvider>().loadWorkspace(widget.retailerId),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF6EDC9E),
                                  foregroundColor: const Color(0xFF0F1513),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                ),
                                child: const Text('Retry', style: TextStyle(fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ))
                : _buildCurrentTab(provider, ws),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tabButton(String label, int index) {
    final selected = _currentTab == index;
    return GestureDetector(
      onTap: () => setState(() => _currentTab = index),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: selected ? const Color(0xFF6EDC9E) : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? const Color(0xFF6EDC9E) : const Color(0xFF5A6F62),
            fontSize: 13,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, RetailerProvider provider, RetailerWorkspace? ws) {
    final name = ws?.retailer.displayName ?? 'Loading...';
    final status = ws?.retailer.status;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: const BoxDecoration(
        border: Border(bottom: BorderSide(color: Color(0xFF1A241F))),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: const Color(0xFF131A17),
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
                Text(
                  name,
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                if (status != null)
                  Text(
                    status.name.toUpperCase(),
                    style: const TextStyle(color: Color(0xFF7A9386), fontSize: 12),
                  ),
              ],
            ),
          ),
          if (status == RetailerStatus.draft)
            GestureDetector(
              onTap: () async {
                final scaffold = ScaffoldMessenger.of(context);
                final error = await provider.activateRetailer(ws!.retailer.id);
                if (error != null && mounted) {
                  scaffold.showSnackBar(SnackBar(content: Text(error)));
                }
              },
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6EDC9E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'Activate',
                  style: TextStyle(color: Color(0xFF6EDC9E), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildCurrentTab(RetailerProvider provider, RetailerWorkspace ws) {
    switch (_currentTab) {
      case 1: return _buildContactsTab(provider, ws);
      case 2: return _buildAddressesTab(provider, ws);
      case 3: return _buildPreferencesTab(provider, ws);
      case 4: return SupplyConfigTab(retailerId: ws.retailer.id);
      default: return _buildOverviewTab(provider, ws);
    }
  }

  Widget _buildOverviewTab(RetailerProvider provider, RetailerWorkspace ws) {
    final r = ws.retailer;
    final c = ws.creditProfile;
    final cp = ws.collectionPreference;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildSectionCard(
          title: 'Basic Info',
          child: Column(
            children: [
              _infoRow('Display Name', r.displayName),
              _infoRow('Legal Name', r.legalName ?? '-'),
              _infoRow('Business Code', r.businessCode ?? '-'),
              _infoRow('Status', r.status.name.toUpperCase()),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Credit Profile',
          action: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF6EDC9E)),
            onPressed: () => _editCreditProfile(provider, ws.retailer.id, c),
          ),
          child: Column(
            children: [
              _infoRow('Credit Enabled', c?.creditEnabled == true ? 'Yes' : 'No'),
              _infoRow('Credit Limit', c?.creditLimit?.toString() ?? '-'),
              _infoRow('Credit Days', c?.creditDays?.toString() ?? '-'),
              _infoRow('Max Outstanding', c?.maximumOutstanding?.toString() ?? '-'),
              _infoRow('Risk Category', c?.riskCategory.name.toUpperCase() ?? '-'),
            ],
          ),
        ),
        const SizedBox(height: 16),
        _buildSectionCard(
          title: 'Collection Preferences',
          action: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF6EDC9E)),
            onPressed: () => _editCollectionPrefs(provider, ws.retailer.id, cp),
          ),
          child: Column(
            children: [
              _infoRow('Payment Method', cp?.preferredPaymentMethod.name.toUpperCase() ?? '-'),
              _infoRow('Collection Day', cp?.preferredCollectionDay ?? '-'),
              _infoRow('Collection Time', cp?.preferredCollectionTime ?? '-'),
              _infoRow('Priority', cp?.collectionPriority.name.toUpperCase() ?? '-'),
              _infoRow('Instructions', cp?.specialInstructions ?? '-'),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editCreditProfile(RetailerProvider provider, String retailerId, CreditProfile? c) async {
    final result = await showDialog<CreditProfileRequest>(
      context: context,
      builder: (ctx) => CreditProfileFormDialog(profile: c),
    );
    if (result != null && mounted) {
      await provider.saveCreditProfile(retailerId, result);
    }
  }

  Future<void> _editCollectionPrefs(RetailerProvider provider, String retailerId, CollectionPreferences? cp) async {
    final result = await showDialog<CollectionPreferencesRequest>(
      context: context,
      builder: (ctx) => CollectionPreferencesFormDialog(preferences: cp),
    );
    if (result != null && mounted) {
      await provider.upsertCollectionPreferences(retailerId, result);
    }
  }

  Widget _buildContactsTab(RetailerProvider provider, RetailerWorkspace ws) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Contacts', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            GestureDetector(
              onTap: () => _showContactForm(provider, ws.retailer.id, null),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6EDC9E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, size: 16, color: Color(0xFF6EDC9E)),
                    SizedBox(width: 6),
                    Text('Add Contact', style: TextStyle(color: Color(0xFF6EDC9E), fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...ws.contacts.map((c) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF131A17),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(c.name, style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('${c.role.name} | ${c.mobile}', style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13)),
                  ],
                ),
              ),
              if (c.isPrimary) const Icon(Icons.star, color: Color(0xFFFFB300), size: 18),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF5A6F62), size: 20),
                color: const Color(0xFF1A241F),
                onSelected: (val) {
                  if (val == 'edit') _showContactForm(provider, ws.retailer.id, c);
                  if (val == 'delete') provider.deactivateContact(ws.retailer.id, c.id);
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
                  const PopupMenuItem(value: 'delete', child: Text('Delete', style: TextStyle(color: Color(0xFFD9534F)))),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }

  Future<void> _showContactForm(RetailerProvider provider, String rId, RetailerContact? c) async {
    final result = await showDialog<RetailerContactRequest>(
      context: context,
      builder: (ctx) => ContactFormDialog(contact: c),
    );
    if (result != null && mounted) {
      if (c == null) {
        await provider.addContact(rId, result);
      } else {
        await provider.updateContact(rId, c.id, result.toJson());
      }
    }
  }

  Widget _buildAddressesTab(RetailerProvider provider, RetailerWorkspace ws) {
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Addresses', style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
            GestureDetector(
              onTap: () => _showAddressForm(provider, ws.retailer.id, null),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFF6EDC9E).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Row(
                  children: [
                    Icon(Icons.add, size: 16, color: Color(0xFF6EDC9E)),
                    SizedBox(width: 6),
                    Text('Add Address', style: TextStyle(color: Color(0xFF6EDC9E), fontSize: 13, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        ...ws.addresses.map((a) => Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            color: const Color(0xFF131A17),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${a.area}, ${a.city}', style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500)),
                    const SizedBox(height: 4),
                    Text('${a.addressType.name} | ${a.state}', style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13)),
                  ],
                ),
              ),
              if (a.isDefault) const Icon(Icons.star, color: Color(0xFFFFB300), size: 18),
              const SizedBox(width: 4),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Color(0xFF5A6F62), size: 20),
                color: const Color(0xFF1A241F),
                onSelected: (val) {
                  if (val == 'edit') _showAddressForm(provider, ws.retailer.id, a);
                  if (val == 'delete') provider.archiveAddress(ws.retailer.id, a.id);
                },
                itemBuilder: (ctx) => [
                  const PopupMenuItem(value: 'edit', child: Text('Edit', style: TextStyle(color: Colors.white))),
                  const PopupMenuItem(value: 'delete', child: Text('Archive', style: TextStyle(color: Color(0xFFD9534F)))),
                ],
              ),
            ],
          ),
        )),
      ],
    );
  }

  Future<void> _showAddressForm(RetailerProvider provider, String rId, RetailerAddress? a) async {
    final result = await showDialog<RetailerAddressRequest>(
      context: context,
      builder: (ctx) => AddressFormDialog(address: a),
    );
    if (result != null && mounted) {
      if (a == null) {
        await provider.addAddress(rId, result);
      } else {
        await provider.updateAddress(rId, a.id, result.toJson());
      }
    }
  }

  Widget _buildPreferencesTab(RetailerProvider provider, RetailerWorkspace ws) {
    final dp = ws.deliveryPreference;
    return ListView(
      padding: const EdgeInsets.all(24),
      children: [
        _buildSectionCard(
          title: 'Delivery Preferences',
          action: IconButton(
            icon: const Icon(Icons.edit_outlined, size: 20, color: Color(0xFF6EDC9E)),
            onPressed: () => _editDeliveryPrefs(provider, ws.retailer.id, dp),
          ),
          child: Column(
            children: [
              _infoRow('Session', dp?.deliverySession.name.toUpperCase() ?? '-'),
              _infoRow('Time Window', dp?.preferredTimeWindow ?? '-'),
              _infoRow('Special Instructions', dp?.specialInstructions ?? '-'),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _editDeliveryPrefs(RetailerProvider provider, String retailerId, DeliveryPreferences? dp) async {
    final result = await showDialog<DeliveryPreferencesRequest>(
      context: context,
      builder: (ctx) => DeliveryPreferencesFormDialog(preferences: dp),
    );
    if (result != null && mounted) {
      await provider.upsertDeliveryPreferences(retailerId, result);
    }
  }

  Widget _buildSectionCard({required String title, required Widget child, Widget? action}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF131A17),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(title, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600)),
              if (action != null) action,
            ],
          ),
          const SizedBox(height: 16),
          child,
        ],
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
            child: Text(label, style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13), overflow: TextOverflow.ellipsis),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(value, style: const TextStyle(color: Colors.white, fontSize: 14), overflow: TextOverflow.ellipsis),
          ),
        ],
      ),
    );
  }
}
