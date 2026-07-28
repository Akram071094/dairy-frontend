import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class PricingModal extends StatefulWidget {
  final String skuId;
  final Pricing? existingPricing;
  const PricingModal({super.key, required this.skuId, this.existingPricing});

  @override
  State<PricingModal> createState() => _PricingModalState();
}

class _PricingModalState extends State<PricingModal> {
  final _formKey = GlobalKey<FormState>();
  final _priceCtl = TextEditingController();
  final _effectiveFromCtl = TextEditingController();
  String _priceType = 'retail';
  String _currency = 'INR';
  DateTime? _effectiveFrom;
  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    if (widget.existingPricing != null) {
      final p = widget.existingPricing!;
      _priceCtl.text = p.price.toString();
      _priceType = p.priceType;
      _currency = p.currency;
      _effectiveFrom = p.effectiveFrom;
      if (_effectiveFrom != null) {
        _effectiveFromCtl.text =
            '${_effectiveFrom!.year}-${_effectiveFrom!.month.toString().padLeft(2, '0')}-${_effectiveFrom!.day.toString().padLeft(2, '0')}';
      }
    }
  }

  @override
  void dispose() {
    _priceCtl.dispose();
    _effectiveFromCtl.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _effectiveFrom ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 365)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _effectiveFrom = picked;
        _effectiveFromCtl.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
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
              const SizedBox(height: 20),
              Row(
                children: [
                  Icon(Icons.currency_rupee_rounded, color: AppColors.primary, size: 24),
                  const SizedBox(width: 8),
                  Text('Update Pricing', style: AppTypography.h3),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Set a new price for this SKU.',
                style: AppTypography.bodySmall.copyWith(color: AppColors.textSecondary),
              ),
              const SizedBox(height: 20),
              DropdownButtonFormField<String>(
                value: _priceType,
                decoration: const InputDecoration(
                  labelText: 'Price Type *',
                  prefixIcon: Icon(Icons.category_outlined, size: 20),
                ),
                items: ['retail', 'wholesale', 'distributor', 'promotional']
                    .map((t) => DropdownMenuItem(value: t, child: Text(t[0].toUpperCase() + t.substring(1))))
                    .toList(),
                onChanged: (v) => setState(() => _priceType = v ?? 'retail'),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                value: _currency,
                decoration: const InputDecoration(
                  labelText: 'Currency *',
                  prefixIcon: Icon(Icons.monetization_on_outlined, size: 20),
                ),
                items: ['INR', 'USD', 'EUR', 'GBP']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => _currency = v ?? 'INR'),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _priceCtl,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Price *',
                  prefixIcon: Icon(Icons.currency_rupee_rounded, size: 20),
                ),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Price is required' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _effectiveFromCtl,
                readOnly: true,
                onTap: _pickDate,
                decoration: const InputDecoration(
                  labelText: 'Effective From *',
                  prefixIcon: Icon(Icons.calendar_today, size: 20),
                ),
                validator: (v) => _effectiveFrom == null ? 'Effective date is required' : null,
              ),
              const SizedBox(height: 24),
              SizedBox(
                width: double.infinity,
                height: 48,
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
                      : const Text('Update Price'),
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
    final price = double.tryParse(_priceCtl.text.trim());
    if (price == null || price <= 0) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Price must be greater than 0'), backgroundColor: Colors.red),
      );
      return;
    }
    if (_effectiveFrom == null) {
      if (!mounted) return;
      setState(() => _submitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Effective date is required'), backgroundColor: Colors.red),
      );
      return;
    }
    final req = PricingUpdateRequest(
      priceType: _priceType,
      price: price,
      currency: _currency,
      effectiveFrom: _effectiveFrom!,
    );
    final provider = context.read<ProductProvider>();
    final error = await provider.updatePricing(widget.skuId, req);
    if (!mounted) return;
    setState(() => _submitting = false);
    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error), backgroundColor: Colors.red.shade700),
      );
    } else {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Pricing updated!'), backgroundColor: AppColors.primary),
      );
    }
  }
}
