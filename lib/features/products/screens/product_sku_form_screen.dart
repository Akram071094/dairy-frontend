import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';
import 'package:dairy_frontend/shared/widgets/inputs/bottom_sheet_selector.dart';

class ProductSKUFormScreen extends StatefulWidget {
  final ProductSKU? sku;

  const ProductSKUFormScreen({super.key, this.sku});

  @override
  State<ProductSKUFormScreen> createState() => _ProductSKUFormScreenState();
}

class _ProductSKUFormScreenState extends State<ProductSKUFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _businessCodeController;
  late TextEditingController _skuNameController;
  late TextEditingController _displayNameController;
  late TextEditingController _qtyController;
  late TextEditingController _sellingPriceController;
  late TextEditingController _costPriceController;
  late TextEditingController _barcodeController;
  late TextEditingController _taxCategoryController;
  
  bool get _isEditing => widget.sku != null;
  String? _selectedFamilyId;
  String? _selectedUnitId;
  String? _selectedPackageId;
  bool _inventoryTracking = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductProvider>().loadProducts();
    });
    _businessCodeController = TextEditingController(text: widget.sku?.businessCode ?? '');
    _skuNameController = TextEditingController(text: widget.sku?.skuName ?? '');
    _displayNameController = TextEditingController(text: widget.sku?.displayName ?? '');
    _qtyController = TextEditingController(text: widget.sku?.measurementQuantity.toString() ?? '');
    _sellingPriceController = TextEditingController(text: widget.sku?.sellingPrice.toString() ?? '');
    _costPriceController = TextEditingController(text: widget.sku?.costPrice.toString() ?? '');
    _barcodeController = TextEditingController(text: widget.sku?.barcode ?? '');
    _taxCategoryController = TextEditingController(text: widget.sku?.taxCategory ?? '');
    
    _selectedFamilyId = widget.sku?.familyId;
    _selectedUnitId = widget.sku?.measurementUnit?.id;
    _selectedPackageId = widget.sku?.packageType?.id;
    _inventoryTracking = widget.sku?.inventoryTracking ?? false;
  }

  @override
  void dispose() {
    _businessCodeController.dispose();
    _skuNameController.dispose();
    _displayNameController.dispose();
    _qtyController.dispose();
    _sellingPriceController.dispose();
    _costPriceController.dispose();
    _barcodeController.dispose();
    _taxCategoryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedFamilyId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a Product Family')));
      return;
    }
    
    if (_selectedUnitId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a Measurement Unit')));
      return;
    }
    if (_selectedPackageId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a Package Type')));
      return;
    }

    setState(() => _isLoading = true);
    
    final provider = context.read<ProductProvider>();
    String? error;

    if (widget.sku == null) {
      // Create
      final req = ProductSKUCreateRequest(
        familyId: _selectedFamilyId!,
        skuName: _skuNameController.text,
        measurementQuantity: double.tryParse(_qtyController.text) ?? 0,
        measurementUnitId: _selectedUnitId!,
        packageTypeId: _selectedPackageId!,
        barcode: _barcodeController.text.isEmpty ? null : _barcodeController.text,
        sellingPrice: double.tryParse(_sellingPriceController.text) ?? 0,
        costPrice: double.tryParse(_costPriceController.text) ?? 0,
        taxCategory: _taxCategoryController.text.isEmpty ? null : _taxCategoryController.text,
        inventoryTracking: _inventoryTracking,
      );
      error = await provider.createSKU(req);
    } else {
      // Update
      final data = {
        'business_code': _businessCodeController.text,
        'family_id': _selectedFamilyId,
        'sku_name': _skuNameController.text,
        'display_name': _displayNameController.text,
        'measurement_quantity': double.tryParse(_qtyController.text) ?? 0,
        'measurement_unit_id': _selectedUnitId,
        'package_type_id': _selectedPackageId,
        'barcode': _barcodeController.text,
        'selling_price': double.tryParse(_sellingPriceController.text) ?? 0,
        'cost_price': double.tryParse(_costPriceController.text) ?? 0,
        'tax_category': _taxCategoryController.text,
        'inventory_tracking': _inventoryTracking,
      };
      error = await provider.updateSKU(widget.sku!.id, data);
    }

    setState(() => _isLoading = false);

    if (error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_isEditing ? 'SKU updated successfully' : 'SKU created successfully'),
            backgroundColor: const Color(0xFF6EDC9E),
          ),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.sku != null;
    final provider = context.watch<ProductProvider>();
    final families = provider.families;
    final units = provider.units;
    final packages = provider.packages;
    final isDataEmpty = families.isEmpty && units.isEmpty && packages.isEmpty;

    if (provider.isLoading) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1513),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF5A8066)),
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'New Product SKU',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (provider.error != null && isDataEmpty) {
      return Scaffold(
        backgroundColor: const Color(0xFF0F1513),
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          leading: IconButton(
            icon: const Icon(Icons.close, color: Color(0xFF5A8066)),
            onPressed: () => context.pop(),
          ),
          title: const Text(
            'New Product SKU',
            style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
        ),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.error_outline, color: Color(0xFFE57373), size: 48),
              const SizedBox(height: 16),
              Text(
                provider.error!,
                style: const TextStyle(color: Color(0xFFE57373), fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 48,
                child: ElevatedButton(
                  onPressed: () => provider.loadProducts(),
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
        ),
      );
    }

    return Scaffold(
      backgroundColor: const Color(0xFF0F1513),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.close, color: Color(0xFF5A8066)),
          onPressed: () => context.pop(),
        ),
        title: Text(
          isEditing ? 'Edit Product SKU' : 'New Product SKU',
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLabel('SKU Name *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _skuNameController,
                  hint: 'e.g. MILK-PREM-1L',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 24),

                _buildLabel('Display Name *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _displayNameController,
                  hint: 'e.g. Premium Milk 1L',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 24),

                _buildLabel('Business Code *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _businessCodeController,
                  hint: 'e.g. BZ-MILK-1L',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 24),

                _buildLabel('Product Family *'),
                const SizedBox(height: 8),
                BottomSheetSelector<ProductFamily>(
                  value: _selectedFamilyId != null 
                    ? families.firstWhere((f) => f.id == _selectedFamilyId, orElse: () => families.first)
                    : null,
                  hint: 'Select Family',
                  items: families,
                  labelBuilder: (f) => f.name,
                  onChanged: (val) => setState(() => _selectedFamilyId = val?.id),
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Measurement Qty'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _qtyController,
                            hint: 'e.g. 1',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Measurement Unit'),
                          const SizedBox(height: 8),
                          BottomSheetSelector<MeasurementUnit>(
                            value: _selectedUnitId != null 
                              ? units.firstWhere((u) => u.id == _selectedUnitId, orElse: () => units.first)
                              : null,
                            hint: 'Select Unit',
                            items: units,
                            labelBuilder: (u) => u.name,
                            onChanged: (val) => setState(() => _selectedUnitId = val?.id),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Package Type'),
                          const SizedBox(height: 8),
                          BottomSheetSelector<PackageType>(
                            value: _selectedPackageId != null 
                              ? packages.firstWhere((p) => p.id == _selectedPackageId, orElse: () => packages.first)
                              : null,
                            hint: 'Select Package',
                            items: packages,
                            labelBuilder: (p) => p.name,
                            onChanged: (val) => setState(() => _selectedPackageId = val?.id),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Barcode (Optional)'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _barcodeController,
                            hint: 'e.g. 8901234567890',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Selling Price'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _sellingPriceController,
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Cost Price'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _costPriceController,
                            hint: '0.00',
                            keyboardType: TextInputType.number,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _buildLabel('Tax Category (Optional)'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _taxCategoryController,
                  hint: 'e.g. GST_18',
                ),
                const SizedBox(height: 24),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildLabel('Enable Inventory Tracking'),
                    Switch(
                      value: _inventoryTracking,
                      activeColor: const Color(0xFF6EDC9E),
                      onChanged: (val) => setState(() => _inventoryTracking = val),
                    ),
                  ],
                ),
                const SizedBox(height: 48),

                SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _submit,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF6EDC9E),
                      foregroundColor: const Color(0xFF0F1513),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      elevation: 0,
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Color(0xFF0F1513)),
                          )
                        : Text(
                            isEditing ? 'Save Changes' : 'Create SKU',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
                ),
                if (isEditing) ...[
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 56,
                    child: TextButton(
                      onPressed: () async {
                        final provider = context.read<ProductProvider>();
                        await provider.archiveSKU(widget.sku!.id);
                        if (context.mounted) {
                          context.pop();
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE57373),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Archive SKU', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
      style: const TextStyle(
        color: Color(0xFF8A9A92),
        fontSize: 14,
        fontWeight: FontWeight.w500,
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      keyboardType: keyboardType,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF5A6F62)),
        filled: true,
        fillColor: const Color(0xFF131A17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A241F)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A241F)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF6EDC9E)),
        ),
      ),
      validator: validator,
    );
  }


}
