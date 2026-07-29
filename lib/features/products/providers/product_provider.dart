import 'package:flutter/foundation.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';
import 'package:dairy_frontend/features/products/services/product_service.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _service;

  ProductProvider({required ProductService productService}) : _service = productService;

  List<ProductSKU> _skus = [];
  List<ProductFamily> _families = [];
  List<ProductCategory> _categories = [];
  List<MeasurementUnit> _units = [];
  List<PackageType> _packages = [];
  bool _isLoading = false;
  String? _error;

  List<ProductSKU> get skus => _skus;
  List<ProductFamily> get families => _families;
  List<ProductCategory> get categories => _categories;
  List<MeasurementUnit> get units => _units;
  List<PackageType> get packages => _packages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setError(String? v) {
    _error = v;
    notifyListeners();
  }

  int get totalSkus => _skus.length;
  int get activeSkus => _skus.where((s) => s.status == EntityStatus.active).length;
  int get totalFamilies => _families.length;
  int get totalCategories => _categories.length;

  Future<void> loadProducts() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    _skus = await _safeCall(() => _service.getProductSKUs(), []);
    _families = await _safeCall(() => _service.getProductFamilies(), []);
    _categories = await _safeCall(() => _service.getProductCategories(), []);
    _units = await _safeCall(() => _service.getMeasurementUnits(), []);
    _packages = await _safeCall(() => _service.getPackageTypes(), []);
    _isLoading = false;
    notifyListeners();
  }

  Future<T> _safeCall<T>(Future<T> Function() fn, T defaultValue) async {
    try {
      return await fn();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error ??= 'Unable to load products';
    }
    return defaultValue;
  }

  // Families
  Future<String?> createFamily(ProductFamilyCreateRequest req) async {
    try {
      final family = await _service.createProductFamily(req);
      _families.insert(0, family);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create product family';
    }
  }

  Future<String?> updateFamily(String id, Map<String, dynamic> data) async {
    try {
      final family = await _service.updateProductFamily(id, data);
      final idx = _families.indexWhere((f) => f.id == id);
      if (idx >= 0) _families[idx] = family;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update product family';
    }
  }

  Future<String?> deleteFamily(String id) async {
    try {
      await _service.deleteProductFamily(id);
      _families.removeWhere((f) => f.id == id);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to delete product family';
    }
  }

  Future<String?> archiveFamily(String id) async {
    try {
      await _service.archiveProductFamily(id);
      _families.removeWhere((f) => f.id == id);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to archive product family';
    }
  }

  // SKUs
  Future<String?> createSKU(ProductSKUCreateRequest req) async {
    try {
      final sku = await _service.createProductSKU(req);
      _skus.insert(0, sku);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create product SKU';
    }
  }

  Future<String?> updateSKU(String id, Map<String, dynamic> data) async {
    try {
      final sku = await _service.updateProductSKU(id, data);
      final idx = _skus.indexWhere((s) => s.id == id);
      if (idx >= 0) _skus[idx] = sku;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update product SKU';
    }
  }

  Future<String?> archiveSKU(String id) async {
    try {
      await _service.archiveProductSKU(id);
      _skus.removeWhere((s) => s.id == id);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to archive product SKU';
    }
  }

  Future<ProductCategory?> createProductCategory(String name) async {
    try {
      final req = ProductCategoryCreateRequest(
        name: name,
        code: name.toUpperCase().replaceAll(' ', '_'),
        businessCode: 'DF',
      );
      final category = await _service.createProductCategory(req);
      _categories.add(category);
      notifyListeners();
      return category;
    } on ApiException catch (e) {
      _setError(e.message);
      return null;
    } catch (_) {
      _setError('Unable to create product category');
      return null;
    }
  }
}
