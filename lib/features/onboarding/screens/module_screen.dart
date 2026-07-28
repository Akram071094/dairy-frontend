import 'package:flutter/material.dart';

const _bg = Color(0xFF0A1210);
const _surface = Color(0xFF111E18);
const _cardStart = Color(0xFF16281E);
const _cardEnd = Color(0xFF131D22);
const _cardBorder = Color(0xFF1E3828);
const _primary = Color(0xFF4CAF50);
const _primaryLight = Color(0xFF81C784);
const _primaryDim = Color(0xFF1B3D1E);
const _amber = Color(0xFFFFB300);
const _text = Color(0xFFE8EDE8);
const _textSec = Color(0xFF889E88);
const _textMuted = Color(0xFF4A5E4A);
const _subBg = Color(0xFF0C1812);
const _subBorder = Color(0xFF1A2E20);

class ModuleScreen extends StatefulWidget {
  final String moduleName;
  final String subModuleName;
  const ModuleScreen({super.key, required this.moduleName, required this.subModuleName});
  @override
  State<ModuleScreen> createState() => _ModuleScreenState();
}

class _ModuleScreenState extends State<ModuleScreen> with TickerProviderStateMixin {
  bool _loading = true;
  String? _detailItem;
  late AnimationController _loadCtrl;

  @override
  void initState() {
    super.initState();
    _loadCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _autoLoad();
  }

  @override
  void dispose() {
    _loadCtrl.dispose();
    super.dispose();
  }

  Future<void> _autoLoad() async {
    _loadCtrl.repeat(reverse: true);
    await Future.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    setState(() => _loading = false);
    _loadCtrl.stop();
  }

  void _showDetail(String item) {
    setState(() => _detailItem = item);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) setState(() { if (_detailItem == item) _detailItem = null; });
    });
  }

  @override
  Widget build(BuildContext context) {
    final icon = _iconFor(widget.moduleName);
    return Scaffold(
      backgroundColor: _bg,
      appBar: AppBar(
        backgroundColor: _surface, elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded, color: _text),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(children: [
          Icon(icon, size: 18, color: _primaryLight),
          gapw(10),
          Expanded(child: Text(widget.subModuleName, style: const TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w600))),
        ]),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(color: _cardBorder.withValues(alpha: 0.4), height: 1),
        ),
      ),
      body: _loading ? _loadingView() : _contentView(),
    );
  }

  IconData _iconFor(String name) {
    switch (name) {
      case 'Dashboard': return Icons.dashboard_rounded;
      case 'Products': return Icons.category_rounded;
      case 'Retailers': return Icons.store_rounded;
      case 'Inventory': return Icons.inventory_2_rounded;
      case 'Planning & Delivery': return Icons.route_rounded;
      case 'Collections': return Icons.payments_rounded;
      case 'Staff': return Icons.people_rounded;
      default: return Icons.widgets_rounded;
    }
  }

  Widget _loadingView() {
    return Center(
      child: AnimatedBuilder(
        animation: _loadCtrl,
        builder: (_, __) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48, height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: SweepGradient(
                    colors: [
                      _primary.withValues(alpha: 0.2 + _loadCtrl.value * 0.8),
                      _amber.withValues(alpha: 0.2 + (1 - _loadCtrl.value) * 0.8),
                      _primary.withValues(alpha: 0.2 + _loadCtrl.value * 0.8),
                    ],
                  ),
                ),
                child: Icon(_iconFor(widget.moduleName), color: _text.withValues(alpha: 0.5), size: 22),
              ),
              gap(20),
              Text('Loading ${widget.subModuleName}...', style: TextStyle(color: _textSec, fontSize: 14)),
            ],
          );
        },
      ),
    );
  }

  Widget _contentView() {
    return Column(
      children: [
        Expanded(child: _moduleLayout()),
        if (_detailItem != null) _detailBar(),
      ],
    );
  }

  Widget _moduleLayout() {
    final m = widget.moduleName;
    final s = widget.subModuleName;

    if (m == 'Dashboard') {
      if (s == 'Summary') return _summaryLayout();
      if (s == 'Recent Activity') return _activityLayout();
    }
    if (m == 'Products') {
      if (s == 'Product Families') return _familyLayout();
      if (s == 'Product SKUs') return _skuLayout();
      if (s == 'Pricing') return _pricingLayout();
    }
    if (m == 'Retailers') {
      if (s == 'All Retailers') return _retailerLayout();
      if (s == 'Add Retailer') return _addFormLayout('retailer');
      if (s == 'Contacts') return _contactsLayout();
    }
    if (m == 'Inventory') {
      if (s == 'Stock Overview') return _stockOverviewLayout();
      if (s == 'Stock Movements') return _movementsLayout();
      if (s == 'Low Stock Alerts') return _alertsLayout();
    }
    if (m == 'Planning & Delivery') {
      if (s == 'Delivery Plans') return _plansLayout();
      if (s == 'Manifests') return _manifestsLayout();
      if (s == 'My Assignments') return _assignmentsLayout();
    }
    if (m == 'Collections') {
      if (s == 'Collections') return _collectionsLayout();
      if (s == 'Outstanding') return _outstandingLayout();
      if (s == 'Credit Management') return _creditLayout();
    }
    if (m == 'Staff') {
      if (s == 'All Staff') return _staffLayout();
      if (s == 'Invite Staff') return _addFormLayout('staff');
      if (s == 'Manage Roles') return _rolesLayout();
    }
    return _defaultLayout();
  }

  Widget _detailBar() {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 300),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: _primaryDim.withValues(alpha: 0.5),
        border: Border(top: BorderSide(color: _primary.withValues(alpha: 0.3))),
      ),
      child: Row(children: [
        Icon(Icons.check_circle_rounded, color: _primaryLight, size: 18),
        gapw(10),
        Expanded(child: Text('$_detailItem loaded', style: const TextStyle(color: _text, fontSize: 13))),
        GestureDetector(
          onTap: () => setState(() => _detailItem = null),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(color: _cardBorder.withValues(alpha: 0.3), borderRadius: BorderRadius.circular(8)),
            child: Text('Close', style: TextStyle(color: _textSec, fontSize: 11)),
          ),
        ),
      ]),
    );
  }

  // ── Summary ────────────────────────────────────────────────

  Widget _summaryLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Quick Overview', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(16),
        _statGrid([
          _statCard('Retailers', '24', Icons.store_rounded, _primaryLight),
          _statCard('Products', '156', Icons.category_rounded, _amber),
          _statCard('Orders', '8', Icons.receipt_rounded, _primary),
          _statCard('Deliveries', '12', Icons.local_shipping_rounded, _primaryLight),
        ]),
        gap(24),
        Text('Recent Activity', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(12),
        _activityItem('Order #1023 delivered', '2 min ago', Icons.check_circle_rounded, _primary),
        _activityItem('New retailer added', '15 min ago', Icons.person_add_rounded, _primaryLight),
        _activityItem('Stock updated - Milk', '1 hr ago', Icons.inventory_rounded, _amber),
        _activityItem('Payment collected', '2 hr ago', Icons.payments_rounded, _primary),
      ]),
    );
  }

  Widget _activityLayout() {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Text('Activity Timeline', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(16),
        _activityItem('Order #1023 delivered', '2 min ago', Icons.check_circle_rounded, _primary),
        _activityItem('New retailer added', '15 min ago', Icons.person_add_rounded, _primaryLight),
        _activityItem('Stock updated - Milk', '1 hr ago', Icons.inventory_rounded, _amber),
        _activityItem('Payment collected', '2 hr ago', Icons.payments_rounded, _primary),
        _activityItem('Staff invited - Sneha Patel', '3 hr ago', Icons.person_add_rounded, _primaryLight),
        _activityItem('Delivery Route B completed', '5 hr ago', Icons.route_rounded, _amber),
      ],
    );
  }

  // ── Products ───────────────────────────────────────────────

  Widget _familyLayout() {
    return _listLayout([
      _tappableItem('Fresh Milk - Dairy Premium', 'SKUs: 4 | Active', Icons.category_rounded),
      _tappableItem('Curd & Yogurt', 'SKUs: 3 | Active', Icons.category_rounded),
      _tappableItem('Butter & Ghee', 'SKUs: 2 | Active', Icons.category_rounded),
      _tappableItem('Cheese Range', 'SKUs: 3 | Active', Icons.category_rounded),
      _tappableItem('Paneer Special', 'SKUs: 2 | Active', Icons.category_rounded),
      _tappableItem('Flavored Milk', 'SKUs: 4 | Active', Icons.category_rounded),
    ]);
  }

  Widget _skuLayout() {
    return _listLayout([
      _tappableItem('Milk-1L (SKU-001)', '\u20B956 | In stock', Icons.inventory_rounded),
      _tappableItem('Curd-500g (SKU-002)', '\u20B940 | In stock', Icons.inventory_rounded),
      _tappableItem('Butter-100g (SKU-003)', '\u20B960 | Low stock', Icons.inventory_rounded),
      _tappableItem('Cheese-200g (SKU-004)', '\u20B980 | In stock', Icons.inventory_rounded),
      _tappableItem('Ghee-1L (SKU-005)', '\u20B9480 | In stock', Icons.inventory_rounded),
      _tappableItem('Paneer-250g (SKU-006)', '\u20B9120 | Out of stock', Icons.inventory_rounded),
    ]);
  }

  Widget _pricingLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Price Matrix', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _subBorder.withValues(alpha: 0.4))),
          child: Column(children: [
            _priceHeader(),
            _priceRow('Fresh Milk (1L)', '\u20B956', '\u20B954', '\u20B952'),
            _priceRow('Curd (500g)', '\u20B940', '\u20B938', '\u20B936'),
            _priceRow('Butter (100g)', '\u20B960', '\u20B958', '\u20B955'),
            _priceRow('Cheese (200g)', '\u20B980', '\u20B978', '\u20B975'),
            _priceRow('Ghee (1L)', '\u20B9500', '\u20B9490', '\u20B9485'),
            _priceRow('Paneer (250g)', '\u20B9125', '\u20B9120', '\u20B9118'),
          ]),
        ),
      ]),
    );
  }

  // ── Retailers ──────────────────────────────────────────────

  Widget _retailerLayout() {
    return _listLayout([
      _tappableItem('FreshMart - Delhi', 'Contact: Rajesh | \u20B945,000/mo', Icons.store_rounded),
      _tappableItem('Daily Needs - Mumbai', 'Contact: Priya | \u20B938,000/mo', Icons.store_rounded),
      _tappableItem('Organic Hub - Bangalore', 'Contact: Amit | \u20B942,000/mo', Icons.store_rounded),
      _tappableItem('Metro Store - Chennai', 'Contact: Sneha | \u20B935,000/mo', Icons.store_rounded),
      _tappableItem('Local Mart - Pune', 'Contact: Vikas | \u20B928,000/mo', Icons.store_rounded),
    ]);
  }

  Widget _contactsLayout() {
    return _listLayout([
      _tappableItem('Rajesh Kumar', 'Manager - FreshMart | +91-98765-43210', Icons.person_rounded),
      _tappableItem('Priya Sharma', 'Accountant - Daily Needs | +91-98765-43211', Icons.person_rounded),
      _tappableItem('Amit Singh', 'Delivery - Organic Hub | +91-98765-43212', Icons.person_rounded),
      _tappableItem('Sneha Patel', 'Sales - Metro Store | +91-98765-43213', Icons.person_rounded),
    ]);
  }

  Widget _addFormLayout(String type) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [_cardStart, _cardEnd]),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: _primary.withValues(alpha: 0.3)),
          ),
          child: Column(children: [
            Icon(type == 'retailer' ? Icons.store_rounded : Icons.person_add_rounded, size: 40, color: _primaryLight),
            gap(16),
            Text('Add New ${type == 'retailer' ? 'Retailer' : 'Staff Member'}', style: const TextStyle(color: _text, fontSize: 17, fontWeight: FontWeight.w600)),
            gap(8),
            Text('Form ready. Fill in details to add a new ${type == 'retailer' ? 'retailer' : 'team member'}.',
              style: TextStyle(color: _textSec, fontSize: 13), textAlign: TextAlign.center),
            gap(20),
            GestureDetector(
              onTap: () => _showDetail('New ${type == 'retailer' ? 'retailer' : 'staff'} form submitted'),
              child: Container(
                width: double.infinity, padding: const EdgeInsets.symmetric(vertical: 14),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(colors: [_primary, Color(0xFF2E7D32)]),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text('Open Form', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
      ]),
    );
  }

  // ── Inventory ──────────────────────────────────────────────

  Widget _stockOverviewLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Stock Levels', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(16),
        _statGrid([
          _statCard('Total Stock', '12,450 L', Icons.inventory_rounded, _primaryLight),
          _statCard('Reserved', '3,200 L', Icons.bookmark_rounded, _amber),
          _statCard('Available', '9,250 L', Icons.check_circle_rounded, _primary),
          _statCard('Low Stock Items', '3', Icons.warning_rounded, _amber),
        ]),
        gap(24),
        Text('By Product', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(12),
        _tappableItem('Fresh Milk', '5,200 L | 2 days of stock', Icons.inventory_rounded, onTap: () => _showDetail('Fresh Milk stock details')),
        _tappableItem('Curd', '3,800 units | 4 days of stock', Icons.inventory_rounded, onTap: () => _showDetail('Curd stock details')),
        _tappableItem('Butter', '450 units | Low stock!', Icons.inventory_rounded, onTap: () => _showDetail('Butter stock details')),
        _tappableItem('Cheese', '1,200 units | 6 days of stock', Icons.inventory_rounded, onTap: () => _showDetail('Cheese stock details')),
      ]),
    );
  }

  Widget _movementsLayout() {
    return _listLayout([
      _tappableItem('IN: Milk delivery from plant', '+2,000 L | 2 hrs ago', Icons.arrow_downward_rounded),
      _tappableItem('OUT: Route A delivery', '-450 L | 3 hrs ago', Icons.arrow_upward_rounded),
      _tappableItem('OUT: Route B delivery', '-380 L | 5 hrs ago', Icons.arrow_upward_rounded),
      _tappableItem('IN: Curd production batch', '+1,000 units | 6 hrs ago', Icons.arrow_downward_rounded),
      _tappableItem('ADJ: Stock count adjustment', '-20 L | Yesterday', Icons.tune_rounded),
    ]);
  }

  Widget _alertsLayout() {
    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(children: [
        _alertCard('Milk - 400 L remaining', 'Below threshold (500 L). Reorder soon.', Icons.warning_amber_rounded, _amber),
        gap(10),
        _alertCard('Curd - 50 units remaining', 'Low stock. 3 days until depletion.', Icons.warning_amber_rounded, _amber),
        gap(10),
        _alertCard('Butter - 30 units remaining', 'Critical low. Immediate reorder needed.', Icons.error_rounded, _primary),
      ]),
    );
  }

  // ── Planning & Delivery ────────────────────────────────────

  Widget _plansLayout() {
    return _listLayout([
      _tappableItem('Route A - North District', 'Today 6:00 AM | Status: Completed', Icons.route_rounded),
      _tappableItem('Route B - South Zone', 'Today 7:00 AM | Status: In Progress', Icons.route_rounded),
      _tappableItem('Route C - East Side', 'Today 8:00 AM | Status: Pending', Icons.route_rounded),
      _tappableItem('Route D - West Area', 'Tomorrow 6:00 AM | Status: Scheduled', Icons.route_rounded),
    ]);
  }

  Widget _manifestsLayout() {
    return _listLayout([
      _tappableItem('Manifest #1023', 'Route A | 150 units | Status: Delivered', Icons.description_rounded),
      _tappableItem('Manifest #1024', 'Route B | 200 units | Status: In Transit', Icons.description_rounded),
      _tappableItem('Manifest #1025', 'Route C | 120 units | Status: Pending', Icons.description_rounded),
      _tappableItem('Manifest #1026', 'Route D | 180 units | Status: Preparing', Icons.description_rounded),
    ]);
  }

  Widget _assignmentsLayout() {
    return _listLayout([
      _tappableItem('Suresh Kumar', 'Route A | Status: Completed | 4.5 hrs', Icons.person_rounded),
      _tappableItem('Ramesh Singh', 'Route B | Status: In Progress | 2 hrs', Icons.person_rounded),
      _tappableItem('Dinesh Patel', 'Route C | Status: Not Started', Icons.person_rounded),
      _tappableItem('Mahesh Verma', 'Route D | Status: Scheduled', Icons.person_rounded),
    ]);
  }

  // ── Collections ────────────────────────────────────────────

  Widget _collectionsLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Collection Overview', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(16),
        _statGrid([
          _statCard('Collected', '\u20B91,85,000', Icons.payments_rounded, _primary),
          _statCard('Pending', '\u20B945,000', Icons.pending_rounded, _amber),
          _statCard('Overdue', '\u20B912,000', Icons.warning_rounded, _primary),
        ]),
        gap(24),
        Text('Recent Collections', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(12),
        _tappableItem('FreshMart - Delhi', '\u20B945,000 | Due 25 Jul', Icons.store_rounded),
        _tappableItem('Daily Needs - Mumbai', '\u20B930,000 | Due 27 Jul', Icons.store_rounded),
        _tappableItem('Organic Hub - Bangalore', '\u20B920,000 | Due 30 Jul', Icons.store_rounded),
      ]),
    );
  }

  Widget _outstandingLayout() {
    return _listLayout([
      _tappableItem('FreshMart - Delhi', '\u20B945,000 | Overdue by 5 days', Icons.payments_rounded),
      _tappableItem('Daily Needs - Mumbai', '\u20B930,000 | Due in 2 days', Icons.payments_rounded),
      _tappableItem('Organic Hub - Bangalore', '\u20B920,000 | Due in 5 days', Icons.payments_rounded),
      _tappableItem('Metro Store - Chennai', '\u20B915,000 | Overdue by 2 days', Icons.payments_rounded),
    ]);
  }

  Widget _creditLayout() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Credit Limits', style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: _subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _subBorder.withValues(alpha: 0.4))),
          child: Column(children: [
            _creditRow('FreshMart', '\u20B950,000', '\u20B945,000', '90%'),
            _creditRow('Daily Needs', '\u20B940,000', '\u20B930,000', '75%'),
            _creditRow('Organic Hub', '\u20B935,000', '\u20B920,000', '57%'),
            _creditRow('Metro Store', '\u20B930,000', '\u20B915,000', '50%'),
          ]),
        ),
      ]),
    );
  }

  // ── Staff ──────────────────────────────────────────────────

  Widget _staffLayout() {
    return _listLayout([
      _tappableItem('Rajesh Kumar', 'Manager | 3 years | +91-98765-43210', Icons.person_rounded),
      _tappableItem('Priya Sharma', 'Accountant | 2 years | +91-98765-43211', Icons.person_rounded),
      _tappableItem('Amit Singh', 'Delivery Staff | 1 year | +91-98765-43212', Icons.person_rounded),
      _tappableItem('Sneha Patel', 'Sales | 6 months | +91-98765-43213', Icons.person_rounded),
      _tappableItem('Vikas Gupta', 'Production | 1 year | +91-98765-43214', Icons.person_rounded),
    ]);
  }

  Widget _rolesLayout() {
    return _listLayout([
      _tappableItem('Admin', 'Full access | 2 staff', Icons.admin_panel_settings_rounded),
      _tappableItem('Manager', 'Operations access | 3 staff', Icons.manage_accounts_rounded),
      _tappableItem('Delivery', 'Routes only | 5 staff', Icons.local_shipping_rounded),
      _tappableItem('Sales', 'Customers only | 2 staff', Icons.people_rounded),
    ]);
  }

  // ── Shared components ──────────────────────────────────────

  Widget _listLayout(List<Widget> items) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(widget.subModuleName, style: TextStyle(color: _textSec, fontSize: 12, fontWeight: FontWeight.w600, letterSpacing: 1)),
        gap(12),
        ...items,
      ],
    );
  }

  Widget _tappableItem(String title, String subtitle, IconData icon, {VoidCallback? onTap}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: GestureDetector(
        onTap: onTap ?? (() => _showDetail(title)),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: _subBg,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _subBorder.withValues(alpha: 0.4)),
          ),
          child: Row(
            children: [
              Container(
                width: 40, height: 40,
                decoration: BoxDecoration(color: _primary.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(10)),
                child: Icon(icon, size: 20, color: _primaryLight),
              ),
              gapw(12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: const TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500)),
                  gap(4),
                  Text(subtitle, style: TextStyle(color: _textSec, fontSize: 12)),
                ]),
              ),
              Icon(Icons.chevron_right_rounded, color: _textMuted, size: 18),
            ],
          ),
        ),
      ),
    );
  }

  Widget _alertCard(String title, String desc, IconData icon, Color color) {
    return GestureDetector(
      onTap: () => _showDetail(title),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: _subBg,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            gapw(12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(title, style: TextStyle(color: _text, fontSize: 14, fontWeight: FontWeight.w500)),
              gap(4),
              Text(desc, style: TextStyle(color: _textSec, fontSize: 12)),
            ])),
          ],
        ),
      ),
    );
  }

  Widget _statGrid(List<Widget> cards) {
    return Wrap(spacing: 8, runSpacing: 8,
      children: cards.map((c) => SizedBox(width: (MediaQuery.of(context).size.width - 56) / (cards.length > 3 ? 3 : cards.length), child: c)).toList(),
    );
  }

  Widget _statCard(String label, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(color: _subBg, borderRadius: BorderRadius.circular(12), border: Border.all(color: _subBorder.withValues(alpha: 0.4))),
      child: Column(children: [
        Icon(icon, size: 18, color: color),
        gap(8),
        Text(value, style: TextStyle(color: _text, fontSize: 15, fontWeight: FontWeight.w700, height: 1.1)),
        gap(4),
        Text(label, style: TextStyle(color: _textSec, fontSize: 11), textAlign: TextAlign.center),
      ]),
    );
  }

  Widget _activityItem(String title, String time, IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        Container(width: 32, height: 32, decoration: BoxDecoration(color: color.withValues(alpha: 0.12), borderRadius: BorderRadius.circular(8)),
          child: Icon(icon, size: 16, color: color)),
        gapw(12),
        Expanded(child: Text(title, style: const TextStyle(color: _text, fontSize: 13))),
        Text(time, style: TextStyle(color: _textMuted, fontSize: 11)),
      ]),
    );
  }

  Widget _priceHeader() {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(children: [
        const Expanded(flex: 3, child: Text('Product', style: TextStyle(color: _textSec, fontSize: 11, fontWeight: FontWeight.w600))),
        const Expanded(child: Text('MRP', textAlign: TextAlign.center, style: TextStyle(color: _textSec, fontSize: 11, fontWeight: FontWeight.w600))),
        const Expanded(child: Text('Dist.', textAlign: TextAlign.center, style: TextStyle(color: _textSec, fontSize: 11, fontWeight: FontWeight.w600))),
        const Expanded(child: Text('Retail', textAlign: TextAlign.center, style: TextStyle(color: _textSec, fontSize: 11, fontWeight: FontWeight.w600))),
      ]),
    );
  }

  Widget _priceRow(String product, String mrp, String dist, String retail) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(children: [
        Expanded(flex: 3, child: Text(product, style: const TextStyle(color: _text, fontSize: 12))),
        Expanded(child: Text(mrp, style: TextStyle(color: _textSec, fontSize: 11), textAlign: TextAlign.center)),
        Expanded(child: Text(dist, style: TextStyle(color: _primaryLight, fontSize: 11), textAlign: TextAlign.center)),
        Expanded(child: Text(retail, style: TextStyle(color: _amber, fontSize: 11), textAlign: TextAlign.center)),
      ]),
    );
  }

  Widget _creditRow(String retailer, String limit, String used, String pct) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text(retailer, style: const TextStyle(color: _text, fontSize: 13, fontWeight: FontWeight.w500)),
          Text('$used / $limit', style: TextStyle(color: _textSec, fontSize: 12)),
        ]),
        gap(6),
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: double.parse(pct.replaceAll('%', '')) / 100,
            backgroundColor: _subBorder.withValues(alpha: 0.5),
            valueColor: AlwaysStoppedAnimation<Color>(double.parse(pct.replaceAll('%', '')) > 80 ? _amber : _primary),
            minHeight: 6,
          ),
        ),
        gap(4),
        Text('$pct utilized', style: TextStyle(color: _textMuted, fontSize: 10)),
      ]),
    );
  }

  Widget _defaultLayout() {
    return Center(child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(Icons.construction_rounded, size: 48, color: _textMuted),
        gap(16),
        Text('${widget.subModuleName} coming soon', style: const TextStyle(color: _text, fontSize: 16, fontWeight: FontWeight.w600)),
        gap(8),
        Text('We\'re building this feature.', style: TextStyle(color: _textSec, fontSize: 13)),
      ]),
    ));
  }

  Widget gap(double h) => SizedBox(height: h);
  Widget gapw(double w) => SizedBox(width: w);
}
