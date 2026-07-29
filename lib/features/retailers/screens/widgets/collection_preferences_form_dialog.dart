import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class CollectionPreferencesFormDialog extends StatefulWidget {
  final CollectionPreferences? preferences;
  
  const CollectionPreferencesFormDialog({super.key, this.preferences});

  @override
  State<CollectionPreferencesFormDialog> createState() => _CollectionPreferencesFormDialogState();
}

class _CollectionPreferencesFormDialogState extends State<CollectionPreferencesFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late PaymentMethod _paymentMethod;
  late CollectionPriority _priority;
  late TextEditingController _collectionDayController;
  late TextEditingController _specialInstructionsController;
  TimeOfDay _collectionTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void initState() {
    super.initState();
    _paymentMethod = widget.preferences?.preferredPaymentMethod ?? PaymentMethod.cash;
    _priority = widget.preferences?.collectionPriority ?? CollectionPriority.medium;
    _collectionDayController = TextEditingController(text: widget.preferences?.preferredCollectionDay ?? '');
    _specialInstructionsController = TextEditingController(text: widget.preferences?.specialInstructions ?? '');
    final raw = widget.preferences?.preferredCollectionTime;
    if (raw != null) {
      final parts = raw.split(':');
      if (parts.length == 2) {
        _collectionTime = TimeOfDay(hour: int.tryParse(parts[0]) ?? 10, minute: int.tryParse(parts[1]) ?? 0);
      }
    }
  }

  @override
  void dispose() {
    _collectionDayController.dispose();
    _specialInstructionsController.dispose();
    super.dispose();
  }

  String get _collectionTimeStr {
    final minute = _collectionTime.minute.toString().padLeft(2, '0');
    final period = _collectionTime.hour >= 12 ? 'PM' : 'AM';
    final h12 = _collectionTime.hour == 0 ? 12 : (_collectionTime.hour > 12 ? _collectionTime.hour - 12 : _collectionTime.hour);
    return '$h12:$minute $period';
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final hour = _collectionTime.hour.toString().padLeft(2, '0');
      final minute = _collectionTime.minute.toString().padLeft(2, '0');
      final req = CollectionPreferencesRequest(
        preferredPaymentMethod: _paymentMethod,
        preferredCollectionDay: _collectionDayController.text,
        preferredCollectionTime: '$hour:$minute',
        collectionPriority: _priority,
        specialInstructions: _specialInstructionsController.text,
      );
      Navigator.of(context).pop(req);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: const Color(0xFF131A17),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Container(
        width: 400,
        padding: const EdgeInsets.all(24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Collection Preferences', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                
                _buildLabel('Payment Method'),
                const SizedBox(height: 8),
                _buildDropdown<PaymentMethod>(
                  value: _paymentMethod,
                  items: PaymentMethod.values.map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(v.name.toUpperCase(), style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => _paymentMethod = v!),
                ),
                const SizedBox(height: 16),

                _buildLabel('Collection Priority'),
                const SizedBox(height: 8),
                _buildDropdown<CollectionPriority>(
                  value: _priority,
                  items: CollectionPriority.values.map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(v.name.toUpperCase(), style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => _priority = v!),
                ),
                const SizedBox(height: 16),

                _buildLabel('Preferred Collection Day'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _collectionDayController,
                  hint: 'e.g. Monday, Friday',
                ),
                const SizedBox(height: 16),

                _buildLabel('Preferred Collection Time'),
                const SizedBox(height: 8),
                _buildTimePicker(
                  label: _collectionTimeStr,
                  onTap: () async {
                    final picked = await showTimePicker(
                      context: context,
                      initialTime: _collectionTime,
                    );
                    if (picked != null) setState(() => _collectionTime = picked);
                  },
                ),
                const SizedBox(height: 16),

                _buildLabel('Special Instructions'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _specialInstructionsController,
                  hint: 'e.g. Call before arriving',
                  maxLines: 3,
                ),
                const SizedBox(height: 32),

                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 16,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.of(context).pop(),
                      child: const Text('Cancel', style: TextStyle(color: Color(0xFF7A9386))),
                    ),
                    SizedBox(
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF6EDC9E),
                          foregroundColor: const Color(0xFF0F1513),
                        ),
                        child: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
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
      style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13, fontWeight: FontWeight.w500),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF5A6F62)),
        filled: true,
        fillColor: const Color(0xFF1A241F),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A241F)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A241F)),
        ),
      ),
    );
  }

  Widget _buildTimePicker({required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        decoration: BoxDecoration(
          color: const Color(0xFF1A241F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1A241F)),
        ),
        child: Row(
          children: [
            const Icon(Icons.access_time, color: Color(0xFF6EDC9E), size: 20),
            const SizedBox(width: 12),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 15)),
          ],
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T value,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: const Color(0xFF1A241F),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF1A241F)),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          dropdownColor: const Color(0xFF1A241F),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}
