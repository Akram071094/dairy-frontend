import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/features/supply_config/models/supply_config_models.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class StandingOrderFormDialog extends StatefulWidget {
  final StandingOrder? order;

  const StandingOrderFormDialog({super.key, this.order});

  @override
  State<StandingOrderFormDialog> createState() => _StandingOrderFormDialogState();
}

class _LineEditorRow {
  String? skuId;
  double quantity = 1;
  UnitOfMeasure unit = UnitOfMeasure.each;
  DeliverySession session = DeliverySession.both;

  _LineEditorRow({
    this.skuId,
    this.quantity = 1,
    this.unit = UnitOfMeasure.each,
    this.session = DeliverySession.both,
  });
}

class _StandingOrderFormDialogState extends State<StandingOrderFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController _nameController;
  late TextEditingController _notesController;
  late DeliverySession _session;
  late Set<String> _days;
  late DateTime _effectiveFrom;
  DateTime? _effectiveTo;
  late List<_LineEditorRow> _lines;

  static const List<String> _allDays = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];

  @override
  void initState() {
    super.initState();
    final o = widget.order;
    _nameController = TextEditingController(text: o?.scheduleName ?? '');
    _notesController = TextEditingController(text: o?.specialNotes ?? '');
    _session = o?.deliverySession ?? DeliverySession.both;
    _days = Set<String>.from(o?.deliveryDays ?? []);
    _effectiveFrom = o?.effectiveFrom ?? DateTime.now();
    _effectiveTo = o?.effectiveTo;
    _lines = (o?.lines ?? []).map((l) => _LineEditorRow(
      skuId: l.skuId,
      quantity: l.quantity,
      unit: l.unit,
      session: l.deliverySession,
    )).toList();
    if (_lines.isEmpty) _lines.add(_LineEditorRow());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final productProvider = context.read<ProductProvider>();
      if (productProvider.skus.isEmpty) productProvider.loadProducts();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: isFrom ? _effectiveFrom : (_effectiveTo ?? _effectiveFrom),
      firstDate: isFrom ? DateTime(now.year, 1, 1) : _effectiveFrom,
      lastDate: DateTime(now.year + 5, 12, 31),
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
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _effectiveFrom = picked;
          if (_effectiveTo != null && _effectiveTo!.isBefore(picked)) _effectiveTo = null;
        } else {
          _effectiveTo = picked;
        }
      });
    }
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      if (_days.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Select at least one delivery day')),
        );
        return;
      }
      final validLines = <_LineEditorRow>[];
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
      final req = StandingOrderCreateRequest(
        scheduleName: _nameController.text.trim(),
        deliverySession: _session,
        deliveryDays: _allDays.where(_days.contains).toList(),
        effectiveFrom: _effectiveFrom,
        effectiveTo: _effectiveTo,
        specialNotes: _notesController.text,
        lines: validLines.map((l) => StandingOrderLineRequest(
          skuId: l.skuId!,
          quantity: l.quantity,
          unit: l.unit,
          deliverySession: l.session,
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
              Text(
                widget.order == null ? 'New Standing Order' : 'Edit Standing Order',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      scLabel('Schedule Name'),
                      const SizedBox(height: 8),
                      scTextField(
                        controller: _nameController,
                        hint: 'e.g. Weekly Milk Delivery',
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'Schedule name is required' : null,
                      ),
                      const SizedBox(height: 16),

                      scLabel('Delivery Session'),
                      const SizedBox(height: 8),
                      scOptionField<DeliverySession>(
                        label: _session.name.toUpperCase(),
                        icon: Icons.schedule,
                        onTap: () async {
                          final selected = await scShowOptions<DeliverySession>(
                            context: context,
                            title: 'Delivery Session',
                            options: DeliverySession.values,
                            labelOf: (v) => v.name.toUpperCase(),
                            selected: _session,
                          );
                          if (selected != null) setState(() => _session = selected);
                        },
                      ),
                      const SizedBox(height: 16),

                      scLabel('Delivery Days'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: _allDays.map((d) {
                          final selected = _days.contains(d);
                          return GestureDetector(
                            onTap: () => setState(() {
                              if (selected) {
                                _days.remove(d);
                              } else {
                                _days.add(d);
                              }
                            }),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                              decoration: BoxDecoration(
                                color: selected ? scGreen.withValues(alpha: 0.15) : scField,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: selected ? scGreen : scBorder,
                                ),
                              ),
                              child: Text(
                                d,
                                style: TextStyle(
                                  color: selected ? scGreen : scSubtext,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 16),

                      scLabel('Effective From'),
                      const SizedBox(height: 8),
                      scPicker(
                        label: scDateOnly(_effectiveFrom),
                        icon: Icons.calendar_today,
                        onTap: () => _pickDate(isFrom: true),
                      ),
                      const SizedBox(height: 16),

                      scLabel('Effective To'),
                      const SizedBox(height: 8),
                      scPicker(
                        label: _effectiveTo != null ? scDateOnly(_effectiveTo!) : 'No end date',
                        icon: Icons.event,
                        onTap: () => _pickDate(isFrom: false),
                      ),
                      const SizedBox(height: 16),

                      scLabel('Special Notes'),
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
                            onTap: () => setState(() => _lines.add(_LineEditorRow())),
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
                      ..._lines.asMap().entries.map((entry) =>
                          _buildLineEditor(entry.key, entry.value, skus, productProvider)),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              scDialogActions(
                context: context,
                onSave: _submit,
                saving: false,
                saveLabel: widget.order == null ? 'Create' : 'Save',
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLineEditor(
      int index, _LineEditorRow line, List<ProductSKU> skus, ProductProvider productProvider) {
    String displayNameFor(String? id) {
      final sku = skus.where((s) => s.id == id).firstOrNull;
      return sku?.displayName ?? '';
    }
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
                  : (displayNameFor(line.skuId).isEmpty ? line.skuId! : displayNameFor(line.skuId)),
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
          const SizedBox(height: 12),
          scLabel('Delivery Session'),
          const SizedBox(height: 8),
          scOptionField<DeliverySession>(
            label: line.session.name.toUpperCase(),
            icon: Icons.schedule,
            onTap: () async {
              final selected = await scShowOptions<DeliverySession>(
                context: context,
                title: 'Delivery Session',
                options: DeliverySession.values,
                labelOf: (v) => v.name.toUpperCase(),
                selected: line.session,
              );
              if (selected != null) setState(() => line.session = selected);
            },
          ),
          const SizedBox(height: 8),
          Text(displayNameFor(line.skuId),
              style: const TextStyle(color: scSubtext, fontSize: 12), overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}
