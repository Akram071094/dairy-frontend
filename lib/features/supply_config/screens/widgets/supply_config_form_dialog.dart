import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/supply_config/models/supply_config_models.dart';
import 'package:dairy_frontend/features/supply_config/screens/widgets/supply_form_helpers.dart';

class SupplyConfigFormDialog extends StatefulWidget {
  final SupplyConfiguration? configuration;

  const SupplyConfigFormDialog({super.key, this.configuration});

  @override
  State<SupplyConfigFormDialog> createState() => _SupplyConfigFormDialogState();
}

class _SupplyConfigFormDialogState extends State<SupplyConfigFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late SupplyModel _supplyModel;
  late DateTime _effectiveFrom;
  DateTime? _effectiveTo;
  late TextEditingController _notesController;

  @override
  void initState() {
    super.initState();
    final c = widget.configuration;
    _supplyModel = c?.supplyModel ?? SupplyModel.standingOrder;
    _effectiveFrom = c?.effectiveFrom ?? DateTime.now();
    _effectiveTo = c?.effectiveTo;
    _notesController = TextEditingController(text: c?.notes ?? '');
  }

  @override
  void dispose() {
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
      Navigator.of(context).pop(SupplyConfigurationCreateRequest(
        supplyModel: _supplyModel,
        effectiveFrom: _effectiveFrom,
        effectiveTo: _effectiveTo,
        notes: _notesController.text,
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: scSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 420,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.configuration == null
                      ? 'Create Supply Configuration'
                      : 'Edit Supply Configuration',
                  style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 24),

                scLabel('Supply Model'),
                const SizedBox(height: 8),
                scOptionField<SupplyModel>(
                  label: _supplyModel.name.split(RegExp(r'(?=[A-Z])')).join(' ').toUpperCase(),
                  icon: Icons.local_shipping_outlined,
                  onTap: () async {
                    final selected = await scShowOptions<SupplyModel>(
                      context: context,
                      title: 'Supply Model',
                      options: SupplyModel.values,
                      labelOf: (v) => v.name.split(RegExp(r'(?=[A-Z])')).join(' ').toUpperCase(),
                      selected: _supplyModel,
                    );
                    if (selected != null) setState(() => _supplyModel = selected);
                  },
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

                scLabel('Notes'),
                const SizedBox(height: 8),
                scTextField(
                  controller: _notesController,
                  hint: 'Optional notes',
                  maxLines: 3,
                ),
                const SizedBox(height: 32),

                scDialogActions(
                  context: context,
                  onSave: _submit,
                  saving: false,
                  saveLabel: widget.configuration == null ? 'Create' : 'Save',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
