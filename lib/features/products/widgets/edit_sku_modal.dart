import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class EditSKUModal extends StatefulWidget {
  final ProductSKU sku;
  const EditSKUModal({super.key, required this.sku});

  @override
  State<EditSKUModal> createState() => _EditSKUModalState();
}

class _EditSKUModalState extends State<EditSKUModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _skuNameCtl;
  late final TextEditingController _qtyCtl;
  late final TextEditingController _sellingPriceCtl;
  late final TextEditingController _costPriceCtl;
  late final TextEditingController _barcodeCtl;

  String? _selectedUnitId;
  String? _selectedPackageId;
  bool _inventoryTracking = false;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _skuNameCtl = TextEditingController(text: widget.sku.skuName);
    _qtyCtl = TextEditingController(text: widget.sku.measurementQuantity.toString());
    _sellingPriceCtl = TextEditingController(text: widget.sku.sellingPrice.toString());
    _costPriceCtl = TextEditingController(text: widget.sku.costPrice > 0 ? widget.sku.costPrice.toString() : '');
    _barcodeCtl = TextEditingController(text: widget.sku.barcode ?? '');
    _selectedUnitId = widget.sku.measurementUnit?.id;
    _selectedPackageId = widget.sku.packageType?.id;
    _inventoryTracking = widget.sku.inventoryTracking;
    final p = context.read<ProductProvider>();
    p.loadUnits();
    p.loadPackages();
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
        child: SingleChildScrollView(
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
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.edit_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Text('Edit SKU', style: AppTypography.h3),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Update SKU details.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _skuNameCtl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'SKU Name *',
                  isDense: true,
                  prefixIcon: Icon(Icons.label_outline, size: 20),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'SKU name is required' : null,
              ),
              const SizedBox(height: 16),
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
                const SizedBox(height: 16),
              ],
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
                const SizedBox(height: 16),
              ],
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
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusMd),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final data = <String, dynamic>{
      'sku_name': _skuNameCtl.text.trim(),
      'measurement_quantity': double.tryParse(_qtyCtl.text.trim()) ?? 0,
      'selling_price': double.tryParse(_sellingPriceCtl.text.trim()) ?? 0,
    };
    final cost = double.tryParse(_costPriceCtl.text.trim());
    if (cost != null && cost > 0) data['cost_price'] = cost;
    final barcode = _barcodeCtl.text.trim();
    if (barcode.isNotEmpty) data['barcode'] = barcode;
    if (_selectedUnitId != null) data['measurement_unit_id'] = _selectedUnitId;
    if (_selectedPackageId != null) data['package_type_id'] = _selectedPackageId;
    data['inventory_tracking'] = _inventoryTracking;

    final provider = context.read<ProductProvider>();
    final error = await provider.updateSKU(widget.sku.id, data);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('SKU updated!'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }
}
