import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class AddressFormDialog extends StatefulWidget {
  final RetailerAddress? address;
  const AddressFormDialog({super.key, this.address});

  @override
  State<AddressFormDialog> createState() => _AddressFormDialogState();
}

class _AddressFormDialogState extends State<AddressFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _countryCtl;
  late TextEditingController _stateCtl;
  late TextEditingController _districtCtl;
  late TextEditingController _cityCtl;
  late TextEditingController _areaCtl;
  late TextEditingController _streetCtl;
  late TextEditingController _landmarkCtl;
  late TextEditingController _postalCodeCtl;
  
  AddressType _selectedType = AddressType.delivery;
  bool _isDefault = false;

  @override
  void initState() {
    super.initState();
    final a = widget.address;
    _countryCtl = TextEditingController(text: a?.country ?? '');
    _stateCtl = TextEditingController(text: a?.state ?? '');
    _districtCtl = TextEditingController(text: a?.district ?? '');
    _cityCtl = TextEditingController(text: a?.city ?? '');
    _areaCtl = TextEditingController(text: a?.area ?? '');
    _streetCtl = TextEditingController(text: a?.street ?? '');
    _landmarkCtl = TextEditingController(text: a?.landmark ?? '');
    _postalCodeCtl = TextEditingController(text: a?.postalCode ?? '');
    
    _selectedType = a?.addressType ?? AddressType.delivery;
    _isDefault = a?.isDefault ?? false;
  }

  @override
  void dispose() {
    _countryCtl.dispose();
    _stateCtl.dispose();
    _districtCtl.dispose();
    _cityCtl.dispose();
    _areaCtl.dispose();
    _streetCtl.dispose();
    _landmarkCtl.dispose();
    _postalCodeCtl.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final req = RetailerAddressRequest(
        addressType: _selectedType,
        country: _countryCtl.text.trim(),
        state: _stateCtl.text.trim(),
        district: _districtCtl.text.trim(),
        city: _cityCtl.text.trim(),
        area: _areaCtl.text.trim(),
        street: _streetCtl.text.trim().isEmpty ? null : _streetCtl.text.trim(),
        landmark: _landmarkCtl.text.trim().isEmpty ? null : _landmarkCtl.text.trim(),
        postalCode: _postalCodeCtl.text.trim().isEmpty ? null : _postalCodeCtl.text.trim(),
        isDefault: _isDefault,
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
        width: 500,
        height: 600,
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(widget.address == null ? 'Add Address' : 'Edit Address',
                style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDropdown('Address Type *'),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(child: _buildField('Country *', _countryCtl, validator: (v) => v!.isEmpty ? 'Required' : null)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildField('State *', _stateCtl, validator: (v) => v!.isEmpty ? 'Required' : null)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(child: _buildField('District *', _districtCtl, validator: (v) => v!.isEmpty ? 'Required' : null)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildField('City *', _cityCtl, validator: (v) => v!.isEmpty ? 'Required' : null)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      _buildField('Area/Neighborhood *', _areaCtl, validator: (v) => v!.isEmpty ? 'Required' : null),
                      const SizedBox(height: 16),

                      _buildField('Street/Building', _streetCtl),
                      const SizedBox(height: 16),
                      
                      Row(
                        children: [
                          Expanded(child: _buildField('Landmark', _landmarkCtl)),
                          const SizedBox(width: 16),
                          Expanded(child: _buildField('Postal Code', _postalCodeCtl, keyboardType: TextInputType.number)),
                        ],
                      ),
                      const SizedBox(height: 16),

                      CheckboxListTile(
                        title: const Text('Default Address', style: TextStyle(color: Color(0xFF7A9386))),
                        value: _isDefault,
                        onChanged: (v) => setState(() => _isDefault = v ?? false),
                        activeColor: const Color(0xFF6EDC9E),
                        checkColor: const Color(0xFF0F1513),
                        controlAffinity: ListTileControlAffinity.leading,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ],
                  ),
                ),
              ),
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
                    child: Text(widget.address == null ? 'Add' : 'Save', style: const TextStyle(fontWeight: FontWeight.bold)),
                  ),
                ),
              ],
            ),
          ],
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
            child: DropdownButton<AddressType>(
              value: _selectedType,
              isExpanded: true,
              dropdownColor: const Color(0xFF1A241F),
              items: AddressType.values.map((r) => DropdownMenuItem(
                value: r,
                child: Text(r.value, style: const TextStyle(color: Colors.white)),
              )).toList(),
              onChanged: (v) => setState(() => _selectedType = v!),
            ),
          ),
        ),
      ],
    );
  }
}
