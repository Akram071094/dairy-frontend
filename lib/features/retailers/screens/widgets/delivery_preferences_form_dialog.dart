import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class DeliveryPreferencesFormDialog extends StatefulWidget {
  final DeliveryPreferences? preferences;
  
  const DeliveryPreferencesFormDialog({super.key, this.preferences});

  @override
  State<DeliveryPreferencesFormDialog> createState() => _DeliveryPreferencesFormDialogState();
}

class _DeliveryPreferencesFormDialogState extends State<DeliveryPreferencesFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late DeliverySession _session;
  late TextEditingController _specialInstructionsController;
  TimeOfDay _startTime = const TimeOfDay(hour: 8, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 10, minute: 0);

  @override
  void initState() {
    super.initState();
    _session = widget.preferences?.deliverySession ?? DeliverySession.morning;
    _specialInstructionsController = TextEditingController(text: widget.preferences?.specialInstructions ?? '');
    final raw = widget.preferences?.preferredTimeWindow;
    if (raw != null && raw.contains('-')) {
      final parts = raw.split('-');
      if (parts.length == 2) {
        final start = _parseTime(parts[0].trim());
        final end = _parseTime(parts[1].trim());
        if (start != null) _startTime = start;
        if (end != null) _endTime = end;
      }
    }
  }

  TimeOfDay? _parseTime(String s) {
    final cleaned = s.replaceAll(RegExp(r'[AMPMampm\s]', multiLine: false), '');
    final parts = cleaned.split(':');
    if (parts.length != 2) return null;
    final h = int.tryParse(parts[0]);
    final m = int.tryParse(parts[1]);
    if (h == null || m == null) return null;
    final isPM = s.toUpperCase().contains('PM');
    final hour24 = isPM ? (h == 12 ? 12 : h + 12) : (h == 12 ? 0 : h);
    return TimeOfDay(hour: hour24, minute: m);
  }

  @override
  void dispose() {
    _specialInstructionsController.dispose();
    super.dispose();
  }

  String _fmt(TimeOfDay t) {
    final h12 = t.hour == 0 ? 12 : (t.hour > 12 ? t.hour - 12 : t.hour);
    final m = t.minute.toString().padLeft(2, '0');
    final p = t.hour >= 12 ? 'PM' : 'AM';
    return '$h12:$m $p';
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final sh = _startTime.hour.toString().padLeft(2, '0');
      final sm = _startTime.minute.toString().padLeft(2, '0');
      final eh = _endTime.hour.toString().padLeft(2, '0');
      final em = _endTime.minute.toString().padLeft(2, '0');
      final req = DeliveryPreferencesRequest(
        deliverySession: _session,
        preferredTimeWindow: '$sh:$sm - $eh:$em',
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
                const Text('Delivery Preferences', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                
                _buildLabel('Delivery Session'),
                const SizedBox(height: 8),
                _buildDropdown<DeliverySession>(
                  value: _session,
                  items: DeliverySession.values.map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(v.name.toUpperCase(), style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => _session = v!),
                ),
                const SizedBox(height: 16),

                _buildLabel('Preferred Time Window'),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildTimePicker(
                        label: _fmt(_startTime),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _startTime,
                          );
                          if (picked != null) setState(() => _startTime = picked);
                        },
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(horizontal: 8),
                      child: Text('to', style: TextStyle(color: Color(0xFF5A6F62))),
                    ),
                    Expanded(
                      child: _buildTimePicker(
                        label: _fmt(_endTime),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _endTime,
                          );
                          if (picked != null) setState(() => _endTime = picked);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                _buildLabel('Special Instructions'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _specialInstructionsController,
                  hint: 'e.g. Deliver at back door',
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
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: const Color(0xFF1A241F),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFF1A241F)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.access_time, color: Color(0xFF6EDC9E), size: 18),
            const SizedBox(width: 8),
            Text(label, style: const TextStyle(color: Colors.white, fontSize: 14)),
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
