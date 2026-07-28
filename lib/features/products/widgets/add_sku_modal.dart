import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class AddSKUModal extends StatefulWidget {
  final String? preSelectedFamilyId;
  const AddSKUModal({super.key, this.preSelectedFamilyId});

  @override
  State<AddSKUModal> createState() => _AddSKUModalState();
}

class _AddSKUModalState extends State<AddSKUModal> {
  int _step = 0;
  final _formKey = GlobalKey<FormState>();

  final _skuNameCtl = TextEditingController();
  final _qtyCtl = TextEditingController();
  final _sellingPriceCtl = TextEditingController();
  final _costPriceCtl = TextEditingController();
  final _barcodeCtl = TextEditingController();

  String? _selectedFamilyId;
  String? _selectedUnitId;
  String? _selectedPackageId;
  bool _inventoryTracking = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    final p = context.read<ProductProvider>();
    p.loadFamilies();
    p.loadUnits();
    p.loadPackages();
    p.loadCategories();
    if (widget.preSelectedFamilyId != null) {
      _selectedFamilyId = widget.preSelectedFamilyId;
    }
  }

  @override
  void dispose() {
    _skuNameCtl.dispose();
    _qtyCtl.dispose();
    _sellingPriceCtl.dispose();
    _costPriceCtl.dispose();
    _barcodeCtl.dispose();
    super.dispose();
  }

  String _buildDisplayName() {
    final p = context.read<ProductProvider>();
    final family = _selectedFamilyId != null
        ? p.familyList.where((f) => f.id == _selectedFamilyId).firstOrNull
        : null;
    final name = _skuNameCtl.text.trim();
    final parts = <String>[];
    if (family != null) parts.add(family.name);
    if (name.isNotEmpty) parts.add(name);
    if (_selectedPackageId != null) {
      final pkg = p.packages.where((p) => p.id == _selectedPackageId).firstOrNull;
      if (pkg != null) parts.add(pkg.name);
    }
    return parts.join(' - ');
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.8,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.widgets_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Text('Add SKU', style: AppTypography.h3),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Step ${_step + 1} of 3',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              LinearProgressIndicator(
                value: (_step + 1) / 3,
                backgroundColor: AppColors.border,
                color: AppColors.primary,
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: _step == 0 ? _buildStep1(provider)
                      : _step == 1 ? _buildStep2(provider)
                      : _buildStep3(provider),
                ),
              ),
              const SizedBox(height: 16),
              _buildActions(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1(ProductProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Family', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        const SizedBox(height: 8),
        if (widget.preSelectedFamilyId != null)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primaryLight,
              borderRadius: AppDimensions.radiusSm,
              border: Border.all(color: AppColors.primary.withOpacity(0.3)),
            ),
            child: Text(
              provider.familyList.where((f) => f.id == _selectedFamilyId).firstOrNull?.name ?? 'Loading...',
              style: AppTypography.bodySmall.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        else if (provider.familyList.isEmpty)
          Text('No families available', style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary))
        else
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.familyList.where((f) => f.status == EntityStatus.active).map((f) {
              final selected = _selectedFamilyId == f.id;
              return GestureDetector(
                onTap: () => setState(() => _selectedFamilyId = selected ? null : f.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: AppDimensions.radiusSm,
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    f.name,
                    style: AppTypography.bodySmall.copyWith(
                      color: selected ? AppColors.textOnPrimary : AppColors.text,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _skuNameCtl,
          textInputAction: TextInputAction.next,
          onFieldSubmitted: (_) => _handleAction(),
          decoration: const InputDecoration(
            labelText: 'SKU Name *',
            isDense: true,
            prefixIcon: Icon(Icons.label_outline, size: 20),
          ),
          onChanged: (_) => setState(() {}),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'SKU name is required' : null,
        ),
      ],
    );
  }

  Widget _buildStep2(ProductProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _qtyCtl,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Quantity *',
            isDense: true,
            prefixIcon: Icon(Icons.straighten, size: 20),
          ),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Quantity is required' : null,
        ),
        const SizedBox(height: 16),
        if (provider.units.isNotEmpty) ...[
          Text('Measurement Unit', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.units.map((u) {
              final selected = _selectedUnitId == u.id;
              return GestureDetector(
                onTap: () => setState(() => _selectedUnitId = selected ? null : u.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: AppDimensions.radiusSm,
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    '${u.symbol ?? u.name} (${u.name})',
                    style: AppTypography.bodySmall.copyWith(
                      color: selected ? AppColors.textOnPrimary : AppColors.text,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
        if (provider.packages.isNotEmpty) ...[
          Text('Package Type', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: provider.packages.map((p) {
              final selected = _selectedPackageId == p.id;
              return GestureDetector(
                onTap: () => setState(() => _selectedPackageId = selected ? null : p.id),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.primary : AppColors.surface,
                    borderRadius: AppDimensions.radiusSm,
                    border: Border.all(
                      color: selected ? AppColors.primary : AppColors.border,
                    ),
                  ),
                  child: Text(
                    p.name,
                    style: AppTypography.bodySmall.copyWith(
                      color: selected ? AppColors.textOnPrimary : AppColors.text,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
        const SizedBox(height: 16),
        TextFormField(
          controller: _sellingPriceCtl,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Selling Price (₹) *',
            isDense: true,
            prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20),
          ),
          validator: (v) => (v == null || v.trim().isEmpty) ? 'Selling price is required' : null,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _costPriceCtl,
          keyboardType: TextInputType.number,
          textInputAction: TextInputAction.next,
          decoration: const InputDecoration(
            labelText: 'Cost Price (₹)',
            isDense: true,
            prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20),
          ),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _barcodeCtl,
          textInputAction: TextInputAction.done,
          onFieldSubmitted: (_) => _handleAction(),
          decoration: const InputDecoration(
            labelText: 'Barcode',
            isDense: true,
            prefixIcon: Icon(Icons.qr_code, size: 20),
          ),
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          value: _inventoryTracking,
          onChanged: (v) => setState(() => _inventoryTracking = v ?? false),
          title: Text('Enable Inventory Tracking',
              style: AppTypography.bodySmall.copyWith(color: AppColors.text)),
          controlAffinity: ListTileControlAffinity.leading,
          contentPadding: EdgeInsets.zero,
        ),
      ],
    );
  }

  Widget _buildStep3(ProductProvider provider) {
    final displayName = _buildDisplayName();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: AppDimensions.radiusMd,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Display Name', style: AppTypography.caption.copyWith(color: AppColors.primary)),
              const SizedBox(height: 4),
              Text(
                displayName.isNotEmpty ? displayName : '(will be auto-generated)',
                style: AppTypography.h4.copyWith(color: AppColors.primary, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        _reviewRow('SKU Name', _skuNameCtl.text),
        _reviewRow('Quantity', _qtyCtl.text),
        if (_selectedUnitId != null) ...[
          const SizedBox(height: 8),
          _reviewRow('Unit', provider.units.where((u) => u.id == _selectedUnitId).firstOrNull?.name ?? ''),
        ],
        if (_selectedPackageId != null) ...[
          const SizedBox(height: 8),
          _reviewRow('Package', provider.packages.where((p) => p.id == _selectedPackageId).firstOrNull?.name ?? ''),
        ],
        const SizedBox(height: 8),
        _reviewRow('Selling Price', '₹${_sellingPriceCtl.text}'),
        if (_costPriceCtl.text.isNotEmpty) ...[
          const SizedBox(height: 8),
          _reviewRow('Cost Price', '₹${_costPriceCtl.text}'),
        ],
        const SizedBox(height: 8),
        _reviewRow('Inventory Tracking', _inventoryTracking ? 'Enabled' : 'Disabled'),
      ],
    );
  }

  Widget _reviewRow(String label, String value) {
    return Row(
      children: [
        Text('$label: ', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
        Text(value, style: AppTypography.bodySmall.copyWith(color: AppColors.text, fontWeight: FontWeight.w500)),
      ],
    );
  }

  Widget _buildActions() {
    return Row(
      children: [
        if (_step > 0)
          Expanded(
            child: OutlinedButton(
              onPressed: () => setState(() => _step--),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.primary,
                side: const BorderSide(color: AppColors.border),
                shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusMd),
                minimumSize: const Size(0, 48),
              ),
              child: const Text('Back'),
            ),
          ),
        if (_step > 0) const SizedBox(width: 12),
        Expanded(
          child: SizedBox(
            height: 48,
            child: ElevatedButton(
              onPressed: _submitting ? null : _handleAction,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.textOnPrimary,
                shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusMd),
              ),
              child: _submitting
                  ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : Text(_step < 2 ? 'Next' : 'Create SKU'),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _handleAction() async {
    if (_step < 2) {
      if (_step == 0) {
        if (_selectedFamilyId == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Please select a family'), backgroundColor: Colors.red),
          );
          return;
        }
      }
      if (!(_formKey.currentState?.validate() ?? false)) return;
      setState(() => _step++);
      return;
    }
    setState(() => _submitting = true);
    if (_selectedUnitId == null) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a measurement unit'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_selectedPackageId == null) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a package type'), backgroundColor: Colors.red),
      );
      return;
    }
    final qty = double.tryParse(_qtyCtl.text.trim());
    if (qty == null || qty <= 0) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Quantity must be greater than 0'), backgroundColor: Colors.red),
      );
      return;
    }
    final price = double.tryParse(_sellingPriceCtl.text.trim());
    if (price == null || price <= 0) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Selling price must be greater than 0'), backgroundColor: Colors.red),
      );
      return;
    }
    final req = ProductSKUCreateRequest(
      familyId: _selectedFamilyId!,
      skuName: _skuNameCtl.text.trim(),
      measurementQuantity: qty,
      measurementUnitId: _selectedUnitId!,
      packageTypeId: _selectedPackageId!,
      barcode: _barcodeCtl.text.trim().isEmpty ? null : _barcodeCtl.text.trim(),
      sellingPrice: price,
      costPrice: double.tryParse(_costPriceCtl.text.trim()),
      inventoryTracking: _inventoryTracking,
    );
    final provider = context.read<ProductProvider>();
    final error = await provider.createSKU(req);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('SKU created!'), backgroundColor: AppColors.primary),
      );
    }
  }
}
