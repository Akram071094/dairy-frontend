import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/retailers/providers/retailer_provider.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';
import 'package:dairy_frontend/shared/widgets/inputs/bottom_sheet_selector.dart';

class RetailerFormScreen extends StatefulWidget {
  final Retailer? retailer;

  const RetailerFormScreen({super.key, this.retailer});

  @override
  State<RetailerFormScreen> createState() => _RetailerFormScreenState();
}

class _RetailerFormScreenState extends State<RetailerFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Basic Info
  late TextEditingController _displayNameController;
  late TextEditingController _legalNameController;
  late TextEditingController _areaIdController;
  
  // Contact Info
  final TextEditingController _contactNameController = TextEditingController();
  final TextEditingController _contactMobileController = TextEditingController();
  final TextEditingController _contactRoleController = TextEditingController(text: 'Owner');
  
  // Address Info
  final TextEditingController _streetController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _postalCodeController = TextEditingController();

  String? _selectedCategoryId;
  bool _isLoading = false;
  bool _isLoadingWorkspace = false;
  
  RetailerContact? _primaryContact;
  RetailerAddress? _primaryAddress;

  @override
  void initState() {
    super.initState();
    _displayNameController = TextEditingController(text: widget.retailer?.displayName ?? '');
    _legalNameController = TextEditingController(text: widget.retailer?.legalName ?? '');
    _areaIdController = TextEditingController(text: widget.retailer?.areaId ?? '');
    _selectedCategoryId = widget.retailer?.businessCategoryId;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final provider = context.read<RetailerProvider>();
      if (provider.businessCategories.isEmpty) {
        provider.loadBusinessCategories();
      }
      
      if (widget.retailer != null) {
        setState(() => _isLoadingWorkspace = true);
        await provider.loadWorkspace(widget.retailer!.id);
        if (mounted && provider.workspace != null) {
          final ws = provider.workspace!;
          if (ws.contacts.isNotEmpty) {
            _primaryContact = ws.contacts.first;
            _contactNameController.text = _primaryContact!.name;
            _contactMobileController.text = _primaryContact!.mobile;
            _contactRoleController.text = _primaryContact!.role.value;
          }
          if (ws.addresses.isNotEmpty) {
            _primaryAddress = ws.addresses.first;
            _streetController.text = _primaryAddress!.street ?? '';
            _cityController.text = _primaryAddress!.city;
            _stateController.text = _primaryAddress!.state;
            _postalCodeController.text = _primaryAddress!.postalCode ?? '';
          }
        }
        if (mounted) setState(() => _isLoadingWorkspace = false);
      }
    });
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    _legalNameController.dispose();
    _areaIdController.dispose();
    _contactNameController.dispose();
    _contactMobileController.dispose();
    _contactRoleController.dispose();
    _streetController.dispose();
    _cityController.dispose();
    _stateController.dispose();
    _postalCodeController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please select a business category')));
      return;
    }

    setState(() => _isLoading = true);
    
    final provider = context.read<RetailerProvider>();
    String? error;

    if (widget.retailer == null) {
      final req = RetailerCreateRequest(
        displayName: _displayNameController.text,
        legalName: _legalNameController.text.isEmpty ? null : _legalNameController.text,
        businessCategoryId: _selectedCategoryId!,
        areaId: _areaIdController.text.isEmpty ? null : _areaIdController.text,
      );

      error = await provider.createRetailer(req);

      if (error == null) {
        final newRetailer = provider.retailers.firstOrNull;
        if (newRetailer != null) {
          if (_contactNameController.text.isNotEmpty) {
            final contactReq = RetailerContactRequest(
              name: _contactNameController.text,
              mobile: _contactMobileController.text,
              role: ContactRoleExtension.fromString(_contactRoleController.text),
            );
            await provider.addContact(newRetailer.id, contactReq);
          }
          if (_cityController.text.isNotEmpty) {
            final addressReq = RetailerAddressRequest(
              state: _stateController.text,
              city: _cityController.text,
              area: _cityController.text,
              street: _streetController.text.isEmpty ? null : _streetController.text,
              postalCode: _postalCodeController.text.isEmpty ? null : _postalCodeController.text,
            );
            await provider.addAddress(newRetailer.id, addressReq);
          }
        }
      }
    } else {
      // Update
      final req = RetailerUpdateRequest(
        displayName: _displayNameController.text,
        legalName: _legalNameController.text.isEmpty ? null : _legalNameController.text,
        businessCategoryId: _selectedCategoryId,
        areaId: _areaIdController.text.isEmpty ? null : _areaIdController.text,
      );
      
      error = await provider.updateRetailer(widget.retailer!.id, req);
      
      if (error == null) {
        if (_contactNameController.text.isNotEmpty) {
          final contactReq = RetailerContactRequest(
            name: _contactNameController.text,
            mobile: _contactMobileController.text,
            role: ContactRoleExtension.fromString(_contactRoleController.text),
          );
          await provider.addContact(widget.retailer!.id, contactReq);
        }
        
        if (_cityController.text.isNotEmpty) {
          final addressReq = RetailerAddressRequest(
            state: _stateController.text,
            city: _cityController.text,
            area: _cityController.text,
            street: _streetController.text.isEmpty ? null : _streetController.text,
            postalCode: _postalCodeController.text.isEmpty ? null : _postalCodeController.text,
          );
          await provider.addAddress(widget.retailer!.id, addressReq);
        }
      }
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
            content: Text(widget.retailer == null ? 'Retailer created successfully' : 'Retailer updated successfully'),
            backgroundColor: const Color(0xFF6EDC9E),
          ),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.retailer != null;
    final categories = context.watch<RetailerProvider>().businessCategories;

    if (_selectedCategoryId != null && !categories.any((c) => c.id == _selectedCategoryId)) {
      _selectedCategoryId = null;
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
          isEditing ? 'Edit Retailer' : 'New Retailer',
          style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: _isLoadingWorkspace 
          ? const Center(child: CircularProgressIndicator(color: Color(0xFF6EDC9E)))
          : Form(
          key: _formKey,
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionTitle('BASIC DETAILS'),
                const SizedBox(height: 16),
                _buildLabel('Display Name (Store Name) *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _displayNameController,
                  hint: 'e.g. Fresh Mart',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                _buildLabel('Legal Name (Optional)'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _legalNameController,
                  hint: 'e.g. Fresh Mart Pvt Ltd',
                ),
                const SizedBox(height: 16),
                _buildLabel('Business Category *'),
                const SizedBox(height: 8),
                BottomSheetSelector<BusinessCategory>(
                  value: _selectedCategoryId != null 
                    ? categories.firstWhere((c) => c.id == _selectedCategoryId, orElse: () => categories.first)
                    : null,
                  hint: 'Select Category',
                  items: categories,
                  labelBuilder: (c) => c.name,
                  onChanged: (val) => setState(() => _selectedCategoryId = val?.id),
                  onCreateNew: (name) async {
                    return await context.read<RetailerProvider>().createBusinessCategory(name);
                  },
                ),
                const SizedBox(height: 32),
                
                _buildSectionTitle('PRIMARY CONTACT'),
                const SizedBox(height: 16),
                _buildLabel('Contact Name *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _contactNameController,
                  hint: 'e.g. John Doe',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Mobile Number *'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _contactMobileController,
                            hint: '10-digit number',
                            keyboardType: TextInputType.phone,
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      flex: 1,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('Role'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _contactRoleController,
                            hint: 'Owner',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 32),

                _buildSectionTitle('PRIMARY ADDRESS'),
                const SizedBox(height: 16),
                _buildLabel('Street / Building *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _streetController,
                  hint: 'e.g. 123 Main St',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('City *'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _cityController,
                            hint: 'City',
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('State *'),
                          const SizedBox(height: 8),
                          _buildTextField(
                            controller: _stateController,
                            hint: 'State',
                            validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _buildLabel('Postal Code'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _postalCodeController,
                  hint: 'e.g. 10001',
                  keyboardType: TextInputType.number,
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
                            isEditing ? 'Save Changes' : 'Create Retailer',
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
                        final provider = context.read<RetailerProvider>();
                        await provider.archiveRetailer(widget.retailer!.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Retailer archived successfully'),
                              backgroundColor: Color(0xFF6EDC9E),
                            ),
                          );
                          context.pop();
                        }
                      },
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFFE57373),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('Archive Retailer', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: Color(0xFF6EDC9E),
        fontSize: 13,
        fontWeight: FontWeight.bold,
        letterSpacing: 1.5,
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
