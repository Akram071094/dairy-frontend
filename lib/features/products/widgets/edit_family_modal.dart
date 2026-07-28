import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class EditFamilyModal extends StatefulWidget {
  final ProductFamily family;
  const EditFamilyModal({super.key, required this.family});

  @override
  State<EditFamilyModal> createState() => _EditFamilyModalState();
}

class _EditFamilyModalState extends State<EditFamilyModal> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameCtl;
  late final TextEditingController _descCtl;
  String? _selectedCategoryId;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _nameCtl = TextEditingController(text: widget.family.name);
    _descCtl = TextEditingController(text: widget.family.description ?? '');
    _selectedCategoryId = widget.family.category?.id;
    context.read<ProductProvider>().loadCategories();
  }

  @override
  void dispose() {
    _nameCtl.dispose();
    _descCtl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductProvider>();
    return Padding(
      padding: EdgeInsets.only(
        left: 24, right: 24, top: 24,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40, height: 4,
                  decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Icon(Icons.edit_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Text('Edit Family', style: AppTypography.h3),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Update product family details.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 16),
              if (provider.categories.isNotEmpty)
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Category', style: AppTypography.caption.copyWith(color: AppColors.textSecondary)),
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: provider.categories.map((cat) {
                        final selected = _selectedCategoryId == cat.id;
                        return GestureDetector(
                          onTap: () => setState(() => _selectedCategoryId = selected ? null : cat.id),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                            decoration: BoxDecoration(
                              color: selected ? AppColors.primary : AppColors.surface,
                              borderRadius: AppDimensions.radiusSm,
                              border: Border.all(
                                color: selected ? AppColors.primary : AppColors.border,
                              ),
                            ),
                            child: Text(
                              cat.name,
                              style: AppTypography.bodySmall.copyWith(
                                color: selected ? AppColors.textOnPrimary : AppColors.text,
                                fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nameCtl,
                textInputAction: TextInputAction.next,
                decoration: const InputDecoration(
                  labelText: 'Family Name *',
                  isDense: true,
                  prefixIcon: Icon(Icons.label_outline, size: 20),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Family name is required' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: _descCtl,
                maxLines: 2,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _submit(),
                decoration: const InputDecoration(
                  labelText: 'Description (optional)',
                  isDense: true,
                  prefixIcon: Icon(Icons.description_outlined, size: 20),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.textOnPrimary,
                    shape: RoundedRectangleBorder(borderRadius: AppDimensions.radiusMd),
                  ),
                  child: _submitting
                      ? const SizedBox(
                          width: 20, height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        )
                      : const Text('Save Changes'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _submitting = true);
    final provider = context.read<ProductProvider>();
    final data = <String, dynamic>{
      'name': _nameCtl.text.trim(),
    };
    final desc = _descCtl.text.trim();
    if (desc.isNotEmpty) data['description'] = desc;
    if (_selectedCategoryId != null) data['category_id'] = _selectedCategoryId;
    final error = await provider.updateFamily(widget.family.id, data);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Family updated!'),
          backgroundColor: AppColors.primary,
        ),
      );
    }
  }
}
