import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class ProductFamilyFormScreen extends StatefulWidget {
  final ProductFamily? family;

  const ProductFamilyFormScreen({super.key, this.family});

  @override
  State<ProductFamilyFormScreen> createState() => _ProductFamilyFormScreenState();
}

class _ProductFamilyFormScreenState extends State<ProductFamilyFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  late TextEditingController _businessCodeController;
  late TextEditingController _nameController;
  late TextEditingController _descriptionController;
  late TextEditingController _categoryController;
  
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _businessCodeController = TextEditingController(text: widget.family?.businessCode ?? '');
    _nameController = TextEditingController(text: widget.family?.name ?? '');
    _descriptionController = TextEditingController(text: widget.family?.description ?? '');
    _categoryController = TextEditingController(text: widget.family?.category?.name ?? '');
  }

  @override
  void dispose() {
    _businessCodeController.dispose();
    _nameController.dispose();
    _descriptionController.dispose();
    _categoryController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);
    
    final provider = context.read<ProductProvider>();
    final name = _categoryController.text.trim();
    String? categoryId;

    if (name.isNotEmpty) {
      final existing = provider.categories.where((c) =>
        c.name.toLowerCase() == name.toLowerCase()).toList();
      if (existing.isNotEmpty) {
        categoryId = existing.first.id;
      } else {
        final created = await provider.createProductCategory(name);
        if (created == null) {
          final apiError = provider.error ?? 'Failed to create category';
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(apiError)));
          }
          setState(() => _isLoading = false);
          return;
        }
        categoryId = created.id;
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Category name is required')),
        );
      }
      setState(() => _isLoading = false);
      return;
    }

    String? error;

    if (widget.family == null) {
      final req = ProductFamilyCreateRequest(
        name: _nameController.text,
        description: _descriptionController.text.isEmpty ? null : _descriptionController.text,
        categoryId: categoryId,
      );
      error = await provider.createFamily(req);
    } else {
      final data = {
        'business_code': _businessCodeController.text,
        'name': _nameController.text,
        if (_descriptionController.text.isNotEmpty) 'description': _descriptionController.text,
        'category_id': categoryId,
      };
      error = await provider.updateFamily(widget.family!.id, data);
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
            content: Text(widget.family == null ? 'Family created successfully' : 'Family updated successfully'),
            backgroundColor: const Color(0xFF6EDC9E),
          ),
        );
        context.pop();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.family != null;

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
          isEditing ? 'Edit Product Family' : 'New Product Family',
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
                _buildLabel('Family Name *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _nameController,
                  hint: 'e.g. Premium Milk',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 24),

                _buildLabel('Business Code *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _businessCodeController,
                  hint: 'e.g. MILK-PREM',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
                ),
                const SizedBox(height: 24),

                _buildLabel('Description'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _descriptionController,
                  hint: 'Detailed description of the family',
                ),
                const SizedBox(height: 24),

                _buildLabel('Category *'),
                const SizedBox(height: 8),
                _buildTextField(
                  controller: _categoryController,
                  hint: 'e.g. Dairy, Milk, Cheese',
                  validator: (v) => v == null || v.isEmpty ? 'Required' : null,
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
                            isEditing ? 'Save Changes' : 'Create Family',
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
                        final confirmed = await showDialog<bool>(
                          context: context,
                          builder: (ctx) => AlertDialog(
                            backgroundColor: const Color(0xFF1A241F),
                            title: const Text('Delete Family', style: TextStyle(color: Colors.white)),
                            content: const Text(
                              'Are you sure you want to delete this product family? This action cannot be undone.',
                              style: TextStyle(color: Color(0xFF8A9A92)),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => ctx.pop(false),
                                child: const Text('Cancel', style: TextStyle(color: Color(0xFF6EDC9E))),
                              ),
                              TextButton(
                                onPressed: () => ctx.pop(true),
                                child: const Text('Delete', style: TextStyle(color: Color(0xFFE57373))),
                              ),
                            ],
                          ),
                        );
                        if (confirmed != true) return;
                        final provider = context.read<ProductProvider>();
                        await provider.deleteFamily(widget.family!.id);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Family deleted successfully'),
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
                      child: const Text('Delete Family', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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
  }) {
    return TextFormField(
      controller: controller,
      style: const TextStyle(color: Colors.white),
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
