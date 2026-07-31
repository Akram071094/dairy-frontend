import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/features/supply_config/models/supply_config_models.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class DailyOrderFormDialog extends StatefulWidget {
  final DateTime? initialDate;

  const DailyOrderFormDialog({super.key, this.initialDate});

  @override
  State<DailyOrderFormDialog> createState() => _DailyOrderFormDialogState();
}

class _DailyOrderLineRow {
  String? skuId;
  double quantity = 1;
  UnitOfMeasure unit = UnitOfMeasure.each;
}

class _DailyOrderFormDialogState extends State<DailyOrderFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late DateTime _orderDate;
  late OrderSource _source;
  late TextEditingController _notesController;
  late List<_DailyOrderLineRow> _lines;

  @override
  void initState() {
    super.initState();
    _orderDate = widget.initialDate ?? DateTime.now();
    _source = OrderSource.manual;
    _notesController = TextEditingController();
    _lines = [_DailyOrderLineRow()];
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final productProvider = context.read<ProductProvider>();
      if (productProvider.skus.isEmpty) productProvider.loadProducts();
    });
  }

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _orderDate,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) => Theme(
        data: ThemeData.dark().copyWith(
          colorScheme: const ColorScheme.dark(
            primary: Color(0xFF6EDC9E),
            surface: Color(0xFF1A241F),
          ),
          dialogBackgroundColor: const Color(0xFF1A241F),
        ),
        child: child!,
      ),
    );
    if (picked != null) setState(() => _orderDate = picked);
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final validLines = <_DailyOrderLineRow>[];
      final seenSkus = <String>{};
      for (final line in _lines) {
        if (line.skuId == null || line.skuId!.isEmpty) continue;
        if (line.quantity <= 0) continue;
        if (seenSkus.contains(line.skuId)) continue;
        seenSkus.add(line.skuId!);
        validLines.add(line);
      }
      if (validLines.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Add at least one valid line with a product and quantity')),
        );
        return;
      }
      final req = DailyOrderCreateRequest(
        orderDate: _orderDate,
        source: _source,
        notes: _notesController.text,
        lines: validLines.map((l) => DailyOrderLineRequest(
          skuId: l.skuId!,
          quantity: l.quantity,
          unit: l.unit,
        )).toList(),
      );
      Navigator.of(context).pop(req);
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<ProductProvider>();
    final skus = productProvider.skus.toList();

    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 460,
        constraints: const BoxConstraints(maxHeight: 640),
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('New Daily Order',
                  style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      scLabel('Order Date'),
                      const SizedBox(height: 8),
                      scPicker(
                        label: scDateOnly(_orderDate),
                        icon: Icons.calendar_today,
                        onTap: _pickDate,
                      ),
                      const SizedBox(height: 16),

                      scLabel('Source'),
                      const SizedBox(height: 8),
                      scOptionField<OrderSource>(
                        label: _source.name.split('_').join(' ').toUpperCase(),
                        icon: Icons.import_contacts,
                        onTap: () async {
                          final selected = await scShowOptions<OrderSource>(
                            context: context,
                            title: 'Source',
                            options: OrderSource.values,
                            labelOf: (v) => v.name.split('_').join(' ').toUpperCase(),
                            selected: _source,
                          );
                          if (selected != null) setState(() => _source = selected);
                        },
                      ),
                      const SizedBox(height: 16),

                      scLabel('Notes'),
                      const SizedBox(height: 8),
                      scTextField(
                        controller: _notesController,
                        hint: 'Optional notes',
                        maxLines: 2,
                      ),
                      const SizedBox(height: 20),

                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Order Lines',
                              style: TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.w600)),
                          GestureDetector(
                            onTap: () => setState(() => _lines.add(_DailyOrderLineRow())),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: scGreen.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.add, size: 16, color: scGreen),
                                  SizedBox(width: 4),
                                  Text('Add Line',
                                      style: TextStyle(color: scGreen, fontSize: 12, fontWeight: FontWeight.w600)),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ..._lines.asMap().entries
                          .map((entry) => _buildLineEditor(entry.key, entry.value, skus, productProvider)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              scDialogActions(
                context: context,
                onSave: _submit,
                saving: false,
                saveLabel: 'Create',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineEditor(
      int index, _DailyOrderLineRow line, List<ProductSKU> skus, ProductProvider productProvider) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF101613),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: scBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text('Line ${index + 1}',
                    style: const TextStyle(color: scSubtext, fontSize: 12, fontWeight: FontWeight.w600)),
              ),
              if (_lines.length > 1)
                GestureDetector(
                  onTap: () => setState(() => _lines.removeAt(index)),
                  child: const Icon(Icons.delete_outline, color: scError, size: 18),
                ),
            ],
          ),
          const SizedBox(height: 10),
          scLabel('Product'),
          const SizedBox(height: 8),
          if (productProvider.isLoading && productProvider.skus.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: scField,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scBorder),
              ),
              child: const Row(
                children: [
                  SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2, color: scGreen),
                  ),
                  SizedBox(width: 12),
                  Text('Loading products...', style: TextStyle(color: scSubtext, fontSize: 14)),
                ],
              ),
            )
          else if (!productProvider.isLoading && skus.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF101613),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: scError.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: scError, size: 18),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      productProvider.error != null
                          ? 'Could not load products: ${productProvider.error}'
                          : 'No products found yet. Create a product in the Products module first.',
                      style: const TextStyle(color: scSubtext, fontSize: 13),
                    ),
                  ),
                  if (productProvider.error != null)
                    GestureDetector(
                      onTap: () => context.read<ProductProvider>().loadProducts(),
                      child: const Text('Retry',
                          style: TextStyle(color: scGreen, fontSize: 13, fontWeight: FontWeight.w600)),
                    ),
                ],
              ),
            )
          else
            scOptionField<String>(
              label: line.skuId == null || line.skuId!.isEmpty
                  ? 'Select product'
                  : (skus.where((s) => s.id == line.skuId).firstOrNull?.displayName ?? line.skuId!),
              icon: Icons.inventory_2_outlined,
              onTap: () async {
                final selected = await scShowOptions<ProductSKU>(
                  context: context,
                  title: 'Select Product',
                  options: skus,
                  labelOf: (s) => s.displayName,
                  selected: skus.where((s) => s.id == line.skuId).firstOrNull,
                );
                if (selected != null) {
                  setState(() => line.skuId = selected.id);
                }
              },
            ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    scLabel('Quantity'),
                    const SizedBox(height: 8),
                    TextFormField(
                      initialValue: line.quantity == line.quantity.roundToDouble()
                          ? line.quantity.toStringAsFixed(0)
                          : line.quantity.toString(),
                      onChanged: (v) => line.quantity = double.tryParse(v) ?? 0,
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      decoration: InputDecoration(
                        hintText: '1',
                        hintStyle: const TextStyle(color: scMuted),
                        filled: true,
                        fillColor: scField,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: scBorder),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: scBorder),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: const BorderSide(color: scGreen, width: 1.5),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    scLabel('Unit'),
                    const SizedBox(height: 8),
                    scOptionField<UnitOfMeasure>(
                      label: line.unit.name.toUpperCase(),
                      icon: Icons.straighten,
                      onTap: () async {
                        final selected = await scShowOptions<UnitOfMeasure>(
                          context: context,
                          title: 'Unit',
                          options: UnitOfMeasure.values,
                          labelOf: (v) => v.name.toUpperCase(),
                          selected: line.unit,
                        );
                        if (selected != null) setState(() => line.unit = selected);
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
