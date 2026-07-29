import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/staff_management/providers/staff_provider.dart';
import 'package:dairy_frontend/features/staff_management/models/staff_model.dart';

class StaffFormScreen extends StatefulWidget {
  final StaffModel? staff;

  const StaffFormScreen({super.key, this.staff});

  @override
  State<StaffFormScreen> createState() => _StaffFormScreenState();
}

class _StaffFormScreenState extends State<StaffFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _emailController;
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  
  String? _selectedRoleId;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _emailController = TextEditingController(text: widget.staff?.email ?? '');
    _firstNameController = TextEditingController(text: widget.staff?.firstName ?? '');
    _lastNameController = TextEditingController(text: widget.staff?.lastName ?? '');
    _phoneController = TextEditingController(text: widget.staff?.phone ?? '');
    
    // Role matching is slightly complex because the StaffModel just has a string `role` (name)
    // but we need a roleId. For simplicity in the UI we will just match the role name if editing.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final provider = context.read<StaffProvider>();
      if (provider.roleList.isEmpty) {
        provider.loadRoles();
      } else if (widget.staff?.role != null) {
        final found = provider.roleList.where((r) => r.name.toLowerCase() == widget.staff!.role!.toLowerCase()).firstOrNull;
        if (found != null) {
          setState(() => _selectedRoleId = found.id);
        }
      }
    });
  }

  @override
  void dispose() {
    _emailController.dispose();
    _firstNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final provider = context.read<StaffProvider>();
    String? error;

    if (widget.staff == null) {
      // Invite
      if (_selectedRoleId == null) {
        setState(() => _isLoading = false);
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a System Role')));
        return;
      }
      final req = UserCreateRequest(
        firstName: _firstNameController.text.isEmpty ? 'Unknown' : _firstNameController.text,
        lastName: _lastNameController.text.isEmpty ? 'Unknown' : _lastNameController.text,
        email: _emailController.text,
        phone: _phoneController.text.isEmpty ? null : _phoneController.text,
        roleIds: [_selectedRoleId!],
      );
      error = await provider.inviteStaff(req);
    } else {
      final data = <String, dynamic>{
        'first_name': _firstNameController.text,
        'last_name': _lastNameController.text,
        'email': _emailController.text,
        if (_phoneController.text.isNotEmpty) 'phone': _phoneController.text,
        if (_selectedRoleId != null) 'role_ids': [_selectedRoleId],
      };
      error = await provider.updateStaff(widget.staff!.id, data);
    }

    setState(() => _isLoading = false);

    if (error != null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error)));
      }
    } else {
      if (mounted) {
        if (widget.staff != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Staff updated successfully'),
              backgroundColor: Color(0xFF6EDC9E),
            ),
          );
          context.read<StaffProvider>().loadStaff();
        }
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.staff != null;
    final roles = context.watch<StaffProvider>().roleList;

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
          isEditing ? 'Edit Staff' : 'Invite Staff',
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
                _buildLabel('Email Address *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _emailController,
                  hint: 'e.g. employee@dairy.com',
                  keyboardType: TextInputType.emailAddress,
                  enabled: true,
                  validator: (v) => v == null || v.isEmpty || !v.contains('@') ? 'Valid email required' : null,
                ),
                const SizedBox(height: 24),

                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('First Name'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _firstNameController,
                            hint: 'First Name',
                            enabled: true,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Last Name'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _lastNameController,
                            hint: 'Last Name',
                            enabled: true,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                _buildLabel('Phone Number'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _phoneController,
                  hint: 'e.g. 1234567890',
                  keyboardType: TextInputType.phone,
                  enabled: true,
                ),
                const SizedBox(height: 24),

                _buildLabel('System Role'),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131A17),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF1A241F)),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      value: _selectedRoleId,
                      isExpanded: true,
                      dropdownColor: const Color(0xFF131A17),
                      hint: const Text('Select Role', style: TextStyle(color: Color(0xFF5A6F62))),
                      items: roles.map((r) {
                        return DropdownMenuItem(
                          value: r.id,
                          child: Text(r.name, style: const TextStyle(color: Colors.white)),
                        );
                      }).toList(),
                      onChanged: (val) => setState(() => _selectedRoleId = val),
                    ),
                  ),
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
                            isEditing ? 'Save Changes' : 'Send Invitation',
                            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                          ),
                  ),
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
    bool enabled = true,
  }) {
    return TextFormField(
      controller: controller,
      style: TextStyle(color: enabled ? Colors.white : const Color(0xFF5A6F62)),
      keyboardType: keyboardType,
      enabled: enabled,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Color(0xFF5A6F62)),
        filled: true,
        fillColor: const Color(0xFF131A17),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF1A241F)),
        ),
        disabledBorder: OutlineInputBorder(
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
