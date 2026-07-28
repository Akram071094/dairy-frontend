import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/chat/models/chat_message.dart';
import 'package:dairy_frontend/features/products/providers/product_provider.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

enum ProductsFlowStep {
  initial,
  createFamilyName,
  createFamilyCode,
  createFamilyDesc,
  createFamilyCategory,
  createFamilyConfirm,
  createSKUFamily,
  createSKUName,
  createSKUDisplayName,
  createSKUCode,
  createSKUQty,
  createSKUUnit,
  createSKUPackage,
  createSKUSellingPrice,
  createSKUCostPrice,
  createSKUConfirm,
  viewFamilies,
  viewSKUs,
  viewSKUsByFamily,
  detailsFamily,
  detailsSKU,
  done,
}

class ProductsConversationFlow {
  ProductsFlowStep _step = ProductsFlowStep.initial;

  String? _familyName;
  String? _familyCode;
  String? _familyDesc;
  String? _categoryId;

  String? _skuFamilyId;
  String? _skuFamilyName;
  String? _skuName;
  String? _skuDisplayName;
  String? _skuCode;
  double _skuQty = 0;
  String? _unitId;
  String? _unitName;
  String? _packageId;
  String? _packageName;
  double _sellingPrice = 0;
  double _costPrice = 0;

  static const _productActions = [
    ActionChoice(
      id: 'createFamily',
      label: 'Create Product Family',
      subtitle: 'Add a new product family',
      icon: Icons.create_new_folder_rounded,
      color: Color(0xFF2563EB),
    ),
    ActionChoice(
      id: 'createSKU',
      label: 'Create Product SKU',
      subtitle: 'Add a new SKU under a family',
      icon: Icons.add_box_rounded,
      color: Color(0xFF0D9488),
    ),
    ActionChoice(
      id: 'viewFamilies',
      label: 'View Families',
      subtitle: 'See all product families',
      icon: Icons.folder_rounded,
      color: Color(0xFF7C3AED),
    ),
    ActionChoice(
      id: 'viewSKUs',
      label: 'View SKUs',
      subtitle: 'Browse products and pricing',
      icon: Icons.inventory_2_rounded,
      color: Color(0xFFDB2777),
    ),
  ];

  void reset() {
    _step = ProductsFlowStep.initial;
    _familyName = null;
    _familyCode = null;
    _familyDesc = null;
    _categoryId = null;
    _skuFamilyId = null;
    _skuFamilyName = null;
    _skuName = null;
    _skuDisplayName = null;
    _skuCode = null;
    _skuQty = 0;
    _unitId = null;
    _unitName = null;
    _packageId = null;
    _packageName = null;
    _sellingPrice = 0;
    _costPrice = 0;
  }

  ProductsFlowStep get currentStep => _step;

  ChatMessage getInitialMessage() {
    _step = ProductsFlowStep.initial;
    return ChatMessage.actionChoices(
      text: 'Here\'s what I can do with Products. Tap an option and I\'ll walk you through it.',
      choices: List.from(_productActions),
      flowId: 'products',
    );
  }

  ChatMessage? handleActionTap(String actionId) {
    switch (actionId) {
      case 'createFamily':
        _step = ProductsFlowStep.createFamilyName;
        return ChatMessage.formField(
          prompt: 'Let\'s create a product family! What should it be called?',
          fieldKey: 'familyName',
          hintText: 'e.g. Fresh Milk Products',
          flowId: 'products',
        );
      case 'createSKU':
        _step = ProductsFlowStep.createSKUFamily;
        return ChatMessage.loading('Loading families...', flowId: 'products');
      case 'viewFamilies':
        _step = ProductsFlowStep.viewFamilies;
        return ChatMessage.loading('Loading product families...', flowId: 'products');
      case 'viewSKUs':
        _step = ProductsFlowStep.viewSKUs;
        return ChatMessage.loading('Loading SKUs...', flowId: 'products');
      case '__confirm_family__':
        _step = ProductsFlowStep.done;
        return ChatMessage.loading('Creating product family...', flowId: 'products');
      case '__confirm_sku__':
        _step = ProductsFlowStep.done;
        return ChatMessage.loading('Creating SKU...', flowId: 'products');
      case '__cancel__':
        _step = ProductsFlowStep.done;
        return ChatMessage.text('Cancelled! Tap "Products" to start again.', flowId: 'products');
      default:
        if (_step == ProductsFlowStep.createSKUUnit) {
          final parts = actionId.split('|');
          if (parts.length == 2) {
            _unitId = parts[0];
            _unitName = parts[1];
            _step = ProductsFlowStep.createSKUPackage;
            return null;
          }
          return null;
        }
        if (_step == ProductsFlowStep.createSKUPackage) {
          final parts = actionId.split('|');
          if (parts.length == 2) {
            _packageId = parts[0] == 'skip' ? null : parts[0];
            _packageName = parts[1];
            _step = ProductsFlowStep.createSKUSellingPrice;
            return ChatMessage.formField(
              prompt: 'Selling price per unit?',
              fieldKey: 'sellingPrice',
              hintText: 'e.g. 60.00',
              flowId: 'products',
            );
          }
          return null;
        }
        if (_step == ProductsFlowStep.createFamilyCategory) {
          _categoryId = actionId == '__no_category__' ? null : actionId;
          return _buildFamilyConfirmMessage();
        }
        if (_step == ProductsFlowStep.createSKUFamily) {
          final parts = actionId.split('|');
          if (parts.length == 2) {
            _skuFamilyId = parts[0];
            _skuFamilyName = parts[1];
            _step = ProductsFlowStep.createSKUName;
            return ChatMessage.formField(
              prompt: 'Great! What\'s the SKU name?',
              fieldKey: 'skuName',
              hintText: 'e.g. Full Cream Milk 1L',
              flowId: 'products',
            );
          }
          return null;
        }
        if (_step == ProductsFlowStep.detailsFamily) {
          _step = ProductsFlowStep.done;
          return ChatMessage.loading('Loading family details...', flowId: 'products');
        }
        if (_step == ProductsFlowStep.detailsSKU) {
          _step = ProductsFlowStep.done;
          return ChatMessage.loading('Loading SKU details...', flowId: 'products');
        }
        if (_step == ProductsFlowStep.viewSKUsByFamily) {
          _skuFamilyId = actionId;
          _step = ProductsFlowStep.done;
          return ChatMessage.loading('Loading SKUs...', flowId: 'products');
        }
        return null;
    }
  }

  ChatMessage? handleTextInput(String text) {
    switch (_step) {
      case ProductsFlowStep.createFamilyName:
        if (text.trim().isEmpty) {
          return ChatMessage.text('Family name can\'t be empty. Try again?', flowId: 'products');
        }
        _familyName = text.trim();
        _step = ProductsFlowStep.createFamilyCode;
        return ChatMessage.formField(
          prompt: 'Give it a business code:',
          fieldKey: 'familyCode',
          hintText: 'e.g. FCM-MILK-001',
          flowId: 'products',
        );

      case ProductsFlowStep.createFamilyCode:
        if (text.trim().isEmpty) {
          return ChatMessage.text('Business code can\'t be empty.', flowId: 'products');
        }
        _familyCode = text.trim();
        _step = ProductsFlowStep.createFamilyDesc;
        return ChatMessage.formField(
          prompt: 'Add a short description (optional):',
          fieldKey: 'familyDesc',
          hintText: 'e.g. All fresh milk and dairy beverage products',
          isOptional: true,
          flowId: 'products',
        );

      case ProductsFlowStep.createFamilyDesc:
        _familyDesc = text.trim().isNotEmpty ? text.trim() : null;
        _step = ProductsFlowStep.createFamilyCategory;
        return null;

      case ProductsFlowStep.createSKUName:
        if (text.trim().isEmpty) {
          return ChatMessage.text('SKU name can\'t be empty.', flowId: 'products');
        }
        _skuName = text.trim();
        _step = ProductsFlowStep.createSKUDisplayName;
        return ChatMessage.formField(
          prompt: 'What\'s the display name?',
          fieldKey: 'skuDisplayName',
          hintText: 'e.g. Full Cream Milk - 1 Litre',
          flowId: 'products',
        );

      case ProductsFlowStep.createSKUDisplayName:
        if (text.trim().isEmpty) {
          return ChatMessage.text('Display name can\'t be empty.', flowId: 'products');
        }
        _skuDisplayName = text.trim();
        _step = ProductsFlowStep.createSKUCode;
        return ChatMessage.formField(
          prompt: 'Business code for this SKU:',
          fieldKey: 'skuCode',
          hintText: 'e.g. SKU-FCM-1L-001',
          flowId: 'products',
        );

      case ProductsFlowStep.createSKUCode:
        if (text.trim().isEmpty) {
          return ChatMessage.text('Business code can\'t be empty.', flowId: 'products');
        }
        _skuCode = text.trim();
        _step = ProductsFlowStep.createSKUQty;
        return ChatMessage.formField(
          prompt: 'What\'s the measurement quantity? (e.g. 1, 0.5, 2)',
          fieldKey: 'skuQty',
          hintText: 'e.g. 1.0',
          flowId: 'products',
        );

      case ProductsFlowStep.createSKUQty:
        final qty = double.tryParse(text.trim());
        if (qty == null || qty <= 0) {
          return ChatMessage.text('Please enter a valid positive number.', flowId: 'products');
        }
        _skuQty = qty;
        _step = ProductsFlowStep.createSKUUnit;
        return null;

      case ProductsFlowStep.createSKUSellingPrice:
        final price = double.tryParse(text.trim());
        if (price == null || price < 0) {
          return ChatMessage.text('Please enter a valid price.', flowId: 'products');
        }
        _sellingPrice = price;
        _step = ProductsFlowStep.createSKUCostPrice;
        return ChatMessage.formField(
          prompt: 'Cost price per unit?',
          fieldKey: 'costPrice',
          hintText: 'e.g. 45.00',
          flowId: 'products',
        );

      case ProductsFlowStep.createSKUCostPrice:
        final price = double.tryParse(text.trim());
        if (price == null || price < 0) {
          return ChatMessage.text('Please enter a valid price.', flowId: 'products');
        }
        _costPrice = price;
        return _buildSKUConfirmMessage();

      default:
        return null;
    }
  }

  Future<ChatMessage?> executeAction(ProductProvider provider) async {
    switch (_step) {
      case ProductsFlowStep.viewFamilies:
        try {
          await provider.loadFamilies();
          final families = provider.familyList;
          if (families.isEmpty) {
            _step = ProductsFlowStep.done;
            return ChatMessage.result(
              isSuccess: true,
              title: 'No Families Yet',
              message: 'Tap "Create Product Family" to add your first one!',
              flowId: 'products',
            );
          }
          final details = families.map((f) {
            final status = f.status == EntityStatus.active ? 'Active' : f.status == EntityStatus.inactive ? 'Inactive' : 'Draft';
            final cat = f.category != null ? ' · ${f.category!.name}' : '';
            return '${f.name} ($status)  · ${f.skuCount} SKUs$cat';
          }).toList();
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: true,
            title: 'Product Families (${families.length})',
            message: 'Here are your product families:',
            details: details,
            flowId: 'products',
          );
        } catch (e) {
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load Families',
            message: 'Something went wrong: $e',
            flowId: 'products',
          );
        }

      case ProductsFlowStep.viewSKUs:
        try {
          await provider.loadSKUs();
          final skus = provider.skuList;
          if (skus.isEmpty) {
            _step = ProductsFlowStep.done;
            return ChatMessage.result(
              isSuccess: true,
              title: 'No SKUs Yet',
              message: 'Tap "Create Product SKU" to add your first one!',
              flowId: 'products',
            );
          }
          final details = skus.map((s) {
            final status = s.status == EntityStatus.active ? 'Active' : s.status == EntityStatus.inactive ? 'Inactive' : 'Draft';
            return '${s.skuName} · ₹${s.sellingPrice.toStringAsFixed(2)} ($status)';
          }).toList();
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: true,
            title: 'SKUs (${skus.length})',
            message: 'Here are your products:',
            details: details,
            flowId: 'products',
          );
        } catch (e) {
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load SKUs',
            message: 'Something went wrong: $e',
            flowId: 'products',
          );
        }

      case ProductsFlowStep.createFamilyCategory:
        try {
          await provider.loadCategories();
          final cats = provider.categories;
          if (cats.isEmpty) {
            return _buildFamilyConfirmMessage();
          }
          final choices = cats.map((c) => ActionChoice(
            id: c.id,
            label: c.name,
            subtitle: c.code,
            icon: Icons.category_rounded,
            color: const Color(0xFF2563EB),
          )).toList();
          choices.insert(0, const ActionChoice(
            id: '__no_category__',
            label: 'None',
            subtitle: 'Skip category',
            icon: Icons.block_rounded,
            color: Color(0xFF9CA3AF),
          ));
          return ChatMessage.actionChoices(
            text: 'Pick a category (optional):',
            choices: choices,
            flowId: 'products',
          );
        } catch (e) {
          return _buildFamilyConfirmMessage();
        }

      case ProductsFlowStep.createSKUFamily:
        try {
          await provider.loadFamilies();
          final families = provider.familyList;
          if (families.isEmpty) {
            return ChatMessage.text(
              'No product families exist yet. Create one first, then come back to add a SKU.',
              flowId: 'products',
            );
          }
          final choices = families.map((f) => ActionChoice(
            id: '${f.id}|${f.name}',
            label: f.name,
            subtitle: '${f.skuCount} SKUs',
            icon: Icons.folder_rounded,
            color: const Color(0xFF0D9488),
          )).toList();
          return ChatMessage.actionChoices(
            text: 'Which family should this SKU belong to?',
            choices: choices,
            flowId: 'products',
          );
        } catch (e) {
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load Families',
            message: 'Something went wrong: $e',
            flowId: 'products',
          );
        }

      case ProductsFlowStep.createSKUUnit:
        try {
          await provider.loadUnits();
          final units = provider.units;
          if (units.isEmpty) {
            return ChatMessage.text(
              'No measurement units available. You can type one manually (e.g. Litre, Kg).',
              flowId: 'products',
            );
          }
          final choices = units.map((u) => ActionChoice(
            id: '${u.id}|${u.name}',
            label: u.name,
            subtitle: '${u.symbol ?? u.code}',
            icon: Icons.straighten_rounded,
            color: const Color(0xFF2563EB),
          )).toList();
          return ChatMessage.actionChoices(
            text: 'Select the measurement unit:',
            choices: choices,
            flowId: 'products',
          );
        } catch (e) {
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load Units',
            message: 'Something went wrong: $e',
            flowId: 'products',
          );
        }

      case ProductsFlowStep.createSKUPackage:
        try {
          await provider.loadPackages();
          final packages = provider.packages;
          if (packages.isEmpty) {
            _step = ProductsFlowStep.createSKUSellingPrice;
            return ChatMessage.formField(
              prompt: 'No package types available. What\'s the selling price? (optional, type 0 to skip)',
              fieldKey: 'sellingPrice',
              hintText: 'e.g. 60.00',
              flowId: 'products',
            );
          }
          final choices = packages.map((p) => ActionChoice(
            id: '${p.id}|${p.name}',
            label: p.name,
            subtitle: p.code,
            icon: Icons.inventory_rounded,
            color: const Color(0xFF7C3AED),
          )).toList();
          choices.insert(0, const ActionChoice(
            id: 'skip|None',
            label: 'None',
            subtitle: 'Skip package type',
            icon: Icons.block_rounded,
            color: Color(0xFF9CA3AF),
          ));
          return ChatMessage.actionChoices(
            text: 'Select package type (optional):',
            choices: choices,
            flowId: 'products',
          );
        } catch (e) {
          _step = ProductsFlowStep.done;
          return ChatMessage.result(
            isSuccess: false,
            title: 'Couldn\'t Load Packages',
            message: 'Something went wrong: $e',
            flowId: 'products',
          );
        }

      case ProductsFlowStep.done:
        if (_familyName != null && _familyCode != null && _categoryId != null) {
          try {
            final err = await provider.createFamily(
              name: _familyName!,
              description: _familyDesc,
              categoryId: _categoryId!,
            );
            if (err != null) {
              return ChatMessage.result(
                isSuccess: false,
                title: 'Couldn\'t Create Family',
                message: err,
                flowId: 'products',
              );
            }
            await provider.loadFamilies();
            return ChatMessage.result(
              isSuccess: true,
              title: 'Family Created!',
              message: '$_familyName has been added.',
              details: [
                'Name: $_familyName',
                'Code: $_familyCode',
                if (_familyDesc != null) 'Description: $_familyDesc',
              ],
              flowId: 'products',
            );
          } catch (e) {
            return ChatMessage.result(
              isSuccess: false,
              title: 'Couldn\'t Create Family',
              message: 'Something went wrong: $e',
              flowId: 'products',
            );
          }
        }

        if (_skuFamilyId != null && _skuName != null && _skuCode != null && _unitId != null && _packageId != null) {
          try {
            final req = ProductSKUCreateRequest(
              familyId: _skuFamilyId!,
              skuName: _skuName!,
              measurementQuantity: _skuQty,
              measurementUnitId: _unitId!,
              packageTypeId: _packageId!,
              sellingPrice: _sellingPrice,
              costPrice: _costPrice > 0 ? _costPrice : null,
            );
            final err = await provider.createSKU(req);
            if (err != null) {
              return ChatMessage.result(
                isSuccess: false,
                title: 'Couldn\'t Create SKU',
                message: err,
                flowId: 'products',
              );
            }
            await provider.loadSKUs();
            final priceInfo = _sellingPrice > 0 ? '₹${_sellingPrice.toStringAsFixed(2)}' : 'Not set';
            return ChatMessage.result(
              isSuccess: true,
              title: 'SKU Created!',
              message: '$_skuName has been added to $_skuFamilyName.',
              details: [
                'Family: $_skuFamilyName',
                'SKU: $_skuName',
                'Code: $_skuCode',
                'Price: $priceInfo',
              ],
              flowId: 'products',
            );
          } catch (e) {
            return ChatMessage.result(
              isSuccess: false,
              title: 'Couldn\'t Create SKU',
              message: 'Something went wrong: $e',
              flowId: 'products',
            );
          }
        }

        return null;

      default:
        return null;
    }
  }

  ChatMessage _buildFamilyConfirmMessage() {
    return ChatMessage.actionChoices(
      text: 'Here\'s the summary:\n\n'
          'Name: $_familyName\n'
          'Code: $_familyCode\n'
          'Description: ${_familyDesc ?? "(not set)"}\n\n'
          'Shall I create this product family?',
      choices: [
        const ActionChoice(
          id: '__confirm_family__',
          label: 'Yes, Create Family',
          subtitle: 'Create the product family now',
          icon: Icons.check_circle_rounded,
          color: Color(0xFF0D9488),
        ),
        const ActionChoice(
          id: '__cancel__',
          label: 'Cancel',
          subtitle: 'Start over',
          icon: Icons.cancel_rounded,
          color: Color(0xFFDC2626),
        ),
      ],
      flowId: 'products',
    );
  }

  ChatMessage _buildSKUConfirmMessage() {
    final unitStr = _unitName ?? '(not set)';
    final pkgStr = _packageName ?? 'None';
    return ChatMessage.actionChoices(
      text: 'Here\'s the summary:\n\n'
          'Family: $_skuFamilyName\n'
          'Name: $_skuName\n'
          'Display Name: $_skuDisplayName\n'
          'Code: $_skuCode\n'
          'Quantity: $_skuQty $unitStr\n'
          'Package: $pkgStr\n'
          'Selling Price: ₹${_sellingPrice.toStringAsFixed(2)}\n'
          'Cost Price: ₹${_costPrice.toStringAsFixed(2)}\n\n'
          'Shall I create this SKU?',
      choices: [
        const ActionChoice(
          id: '__confirm_sku__',
          label: 'Yes, Create SKU',
          subtitle: 'Create the SKU now',
          icon: Icons.check_circle_rounded,
          color: Color(0xFF0D9488),
        ),
        const ActionChoice(
          id: '__cancel__',
          label: 'Cancel',
          subtitle: 'Start over',
          icon: Icons.cancel_rounded,
          color: Color(0xFFDC2626),
        ),
      ],
      flowId: 'products',
    );
  }
}
