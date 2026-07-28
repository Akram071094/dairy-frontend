import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:dairy_frontend/core/theme/app_colors.dart';
import 'package:dairy_frontend/core/theme/app_dimensions.dart';
import 'package:dairy_frontend/core/theme/app_typography.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';
import 'package:dairy_frontend/features/products/screens/family_detail_screen.dart';
import 'package:dairy_frontend/features/products/screens/sku_detail_screen.dart';

class GlobalSearchScreen extends StatefulWidget {
  const GlobalSearchScreen({super.key});

  @override
  State<GlobalSearchScreen> createState() => _GlobalSearchScreenState();
}

class _GlobalSearchScreenState extends State<GlobalSearchScreen> {
  final _searchCtl = TextEditingController();
  final _focusNode = FocusNode();
  List<ProductFamily> _familyResults = [];
  List<ProductSKU> _skuResults = [];
  bool _searching = false;
  String _typeFilter = 'all';

  @override
  void initState() {
    super.initState();
    _focusNode.requestFocus();
  }

  @override
  void dispose() {
    _searchCtl.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  Future<void> _search(String query) async {
    if (query.trim().isEmpty) {
      setState(() {
        _familyResults = [];
        _skuResults = [];
        _searching = false;
      });
      return;
    }
    setState(() => _searching = true);
    final provider = context.read<ProductProvider>();
    final families = _typeFilter == 'all' || _typeFilter == 'families'
        ? await provider.searchFamilies(query.trim()) : <ProductFamily>[];
    final skus = _typeFilter == 'all' || _typeFilter == 'skus'
        ? await provider.searchSKUs(query.trim()) : <ProductSKU>[];
    if (!mounted) return;
    setState(() {
      _familyResults = families;
      _skuResults = skus;
      _searching = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceDim,
      body: SafeArea(
        child: Column(
          children: [
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchCtl,
                      focusNode: _focusNode,
                      autofocus: true,
                      decoration: InputDecoration(
                        hintText: 'Search products...',
                        filled: true,
                        fillColor: AppColors.surfaceDim,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: _searchCtl.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () {
                                  _searchCtl.clear();
                                  _search('');
                                },
                              )
                            : null,
                      ),
                      onChanged: _search,
                    ),
                  ),
                ],
              ),
            ),
            Container(
              color: AppColors.surface,
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
              child: Row(
                children: ['all', 'families', 'skus'].map((f) {
                  final selected = _typeFilter == f;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: GestureDetector(
                      onTap: () => setState(() {
                        _typeFilter = f;
                        _search(_searchCtl.text);
                      }),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: selected ? AppColors.primary : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: selected ? AppColors.primary : AppColors.border,
                          ),
                        ),
                        child: Text(
                          f.toUpperCase(),
                          style: AppTypography.caption.copyWith(
                            color: selected ? AppColors.textOnPrimary : AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
            Expanded(
              child: _searching
                  ? const Center(child: CircularProgressIndicator())
                  : _searchCtl.text.trim().isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.search_rounded, size: 64, color: AppColors.textSecondary.withOpacity(0.3)),
                              const SizedBox(height: 12),
                              Text('Search products and families', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                            ],
                          ),
                        )
                      : _familyResults.isEmpty && _skuResults.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.search_off_rounded, size: 64, color: AppColors.textSecondary.withOpacity(0.3)),
                                  const SizedBox(height: 12),
                                  Text('No results found', style: AppTypography.body.copyWith(color: AppColors.textSecondary)),
                                ],
                              ),
                            )
                          : ListView(
                              padding: const EdgeInsets.all(16),
                              children: [
                                if (_familyResults.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text('FAMILIES', style: AppTypography.caption.copyWith(
                                      color: AppColors.primary, fontWeight: FontWeight.w600,
                                    )),
                                  ),
                                  ..._familyResults.map((f) => _buildFamilyResult(f)),
                                  const SizedBox(height: 16),
                                ],
                                if (_skuResults.isNotEmpty) ...[
                                  Padding(
                                    padding: const EdgeInsets.only(bottom: 8),
                                    child: Text('SKUS', style: AppTypography.caption.copyWith(
                                      color: AppColors.secondary, fontWeight: FontWeight.w600,
                                    )),
                                  ),
                                  ..._skuResults.map((s) => _buildSKUResult(s)),
                                ],
                              ],
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFamilyResult(ProductFamily family) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
      ),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.primaryLight,
            borderRadius: AppDimensions.radiusSm,
          ),
          child: Icon(Icons.inventory_2_rounded, color: AppColors.primary, size: 20),
        ),
        title: Text(family.name, style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('${family.skuCount} SKUs', style: AppTypography.caption),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => FamilyDetailScreen(familyId: family.id, familyName: family.name),
          ),
        ),
      ),
    );
  }

  Widget _buildSKUResult(ProductSKU sku) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: AppDimensions.radiusMd,
      ),
      child: ListTile(
        leading: Container(
          width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.secondaryLight,
            borderRadius: AppDimensions.radiusSm,
          ),
          child: Icon(Icons.widgets_rounded, color: AppColors.secondary, size: 20),
        ),
        title: Text(sku.displayName.isNotEmpty ? sku.displayName : sku.skuName,
            style: AppTypography.bodySmall.copyWith(fontWeight: FontWeight.w600)),
        subtitle: Text('₹${sku.sellingPrice.toStringAsFixed(2)}', style: AppTypography.caption),
        trailing: const Icon(Icons.chevron_right, size: 20),
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => SKUDetailScreen(
              skuId: sku.id,
              skuName: sku.displayName.isNotEmpty ? sku.displayName : sku.skuName,
            ),
          ),
        ),
      ),
    );
  }
}
