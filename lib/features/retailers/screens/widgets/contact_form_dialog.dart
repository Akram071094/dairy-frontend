import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class ContactFormDialog extends StatefulWidget {
  final RetailerContact? contact;
  const ContactFormDialog({super.key, this.contact});

  @override
  State<ContactFormDialog> createState() => _ContactFormDialogState();
}

class _ContactFormDialogState extends State<ContactFormDialog> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtl;
  late TextEditingController _mobileCtl;
  late TextEditingController _emailCtl;
  late TextEditingController _whatsappCtl;
  
  ContactRole _selectedRole = ContactRole.other;
  bool _isPrimary = false;

  @override
  void initState() {
    super.initState();
    final c = widget.contact;
    _nameCtl = TextEditingController(text: c?.name ?? '');
    _mobileCtl = TextEditingController(text: c?.mobile ?? '');
    _emailCtl = TextEditingController(text: c?.email ?? '');
    _whatsappCtl = TextEditingController(text: c?.whatsappNumber ?? '');
    _selectedRole = c?.role ?? ContactRole.other;
    _isPrimary = c?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _mobileCtl.dispose();
    _emailCtl.dispose();
    _whatsappCtl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final req = RetailerContactRequest(
        name: _nameCtl.text.trim(),
        role: _selectedRole,
        mobile: _mobileCtl.text.trim(),
        email: _emailCtl.text.trim().isEmpty ? null : _emailCtl.text.trim(),
        whatsappNumber: _whatsappCtl.text.trim().isEmpty ? null : _whatsappCtl.text.trim(),
        isPrimary: _isPrimary,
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
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(widget.contact == null ? 'Add Contact' : 'Edit Contact',
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                
                _buildField('Name *', _nameCtl, validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 16),
                
                _buildDropdown('Role *'),
                const SizedBox(height: 16),

                _buildField('Mobile *', _mobileCtl, keyboardType: TextInputType.phone, validator: (v) => v!.isEmpty ? 'Required' : null),
                const SizedBox(height: 16),

                _buildField('WhatsApp', _whatsappCtl, keyboardType: TextInputType.phone),
                const SizedBox(height: 16),

                _buildField('Email', _emailCtl, keyboardType: TextInputType.emailAddress),
                const SizedBox(height: 16),

                CheckboxListTile(
                  title: const Text('Primary Contact', style: TextStyle(color: Color(0xFF7A9386))),
                  value: _isPrimary,
                  onChanged: (v) => setState(() => _isPrimary = v ?? false),
                  activeColor: const Color(0xFF6EDC9E),
                  checkColor: const Color(0xFF0F1513),
                  controlAffinity: ListTileControlAffinity.leading,
                  contentPadding: EdgeInsets.zero,
                ),
                
                const SizedBox(height: 24),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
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
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        child: Text(widget.contact == null ? 'Add' : 'Save', style: const TextStyle(fontWeight: FontWeight.bold)),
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

  Widget _buildField(String label, TextEditingController ctl, {TextInputType? keyboardType, String? Function(String?)? validator}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13)),
        const SizedBox(height: 6),
        TextFormField(
          controller: ctl,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white),
          decoration: InputDecoration(
            filled: true,
            fillColor: const Color(0xFF1A241F),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          ),
          validator: validator,
        ),
      ],
    );
  }

  Widget _buildDropdown(String label) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF7A9386), fontSize: 13)),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          decoration: BoxDecoration(
            color: const Color(0xFF1A241F),
            borderRadius: BorderRadius.circular(8),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<ContactRole>(
              value: _selectedRole,
              isExpanded: true,
              dropdownColor: const Color(0xFF1A241F),
              items: ContactRole.values.map((r) => DropdownMenuItem(
                value: r,
                child: Text(r.value, style: const TextStyle(color: Colors.white)),
              )).toList(),
              onChanged: (v) => setState(() => _selectedRole = v!),
            ),
          ),
        ),
      ],
    );
  }
}
