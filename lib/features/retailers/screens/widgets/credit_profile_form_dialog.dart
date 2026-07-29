import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class CreditProfileFormDialog extends StatefulWidget {
  final CreditProfile? profile;
  
  const CreditProfileFormDialog({super.key, this.profile});

  @override
  State<CreditProfileFormDialog> createState() => _CreditProfileFormDialogState();
}

class _CreditProfileFormDialogState extends State<CreditProfileFormDialog> {
  final _formKey = GlobalKey<FormState>();
  
  late bool _creditEnabled;
  late TextEditingController _creditLimitController;
  late TextEditingController _creditDaysController;
  late TextEditingController _maximumOutstandingController;
  late CollectionPriority _collectionPriority;
  late RiskCategory _riskCategory;

  @override
  void initState() {
    super.initState();
    _creditEnabled = widget.profile?.creditEnabled ?? false;
    _creditLimitController = TextEditingController(text: widget.profile?.creditLimit?.toString() ?? '');
    _creditDaysController = TextEditingController(text: widget.profile?.creditDays?.toString() ?? '');
    _maximumOutstandingController = TextEditingController(text: widget.profile?.maximumOutstanding?.toString() ?? '');
    _collectionPriority = widget.profile?.collectionPriority ?? CollectionPriority.medium;
    _riskCategory = widget.profile?.riskCategory ?? RiskCategory.medium;
  }

  @override
  void dispose() {
    _creditLimitController.dispose();
    _creditDaysController.dispose();
    _maximumOutstandingController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState!.validate()) {
      final req = CreditProfileRequest(
        creditEnabled: _creditEnabled,
        creditLimit: double.tryParse(_creditLimitController.text),
        creditDays: int.tryParse(_creditDaysController.text),
        maximumOutstanding: double.tryParse(_maximumOutstandingController.text),
        collectionPriority: _collectionPriority,
        riskCategory: _riskCategory,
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
                const Text('Credit Profile', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 24),
                
                SwitchListTile(
                  title: const Text('Credit Enabled', style: TextStyle(color: Color(0xFF7A9386))),
                  value: _creditEnabled,
                  activeThumbColor: const Color(0xFF6EDC9E),
                  onChanged: (val) => setState(() => _creditEnabled = val),
                  contentPadding: EdgeInsets.zero,
                ),
                const SizedBox(height: 16),
                
                if (_creditEnabled) ...[
                  _buildLabel('Credit Limit'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _creditLimitController,
                    hint: 'e.g. 50000',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('Credit Days'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _creditDaysController,
                    hint: 'e.g. 30',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),

                  _buildLabel('Max Outstanding Allowed'),
                  const SizedBox(height: 8),
                  _buildTextField(
                    controller: _maximumOutstandingController,
                    hint: 'e.g. 75000',
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 16),
                ],

                _buildLabel('Collection Priority'),
                const SizedBox(height: 8),
                _buildDropdown<CollectionPriority>(
                  value: _collectionPriority,
                  items: CollectionPriority.values.map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(v.name.toUpperCase(), style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => _collectionPriority = v!),
                ),
                const SizedBox(height: 16),

                _buildLabel('Risk Category'),
                const SizedBox(height: 8),
                _buildDropdown<RiskCategory>(
                  value: _riskCategory,
                  items: RiskCategory.values.map((v) => DropdownMenuItem(
                    value: v,
                    child: Text(v.name.toUpperCase(), style: const TextStyle(color: Colors.white)),
                  )).toList(),
                  onChanged: (v) => setState(() => _riskCategory = v!),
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
