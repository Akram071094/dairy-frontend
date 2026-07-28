import 'package:flutter/foundation.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/products/services/product_service.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class ProductProvider extends ChangeNotifier {
  final ProductService _productService;

  ProductProvider({required ApiClient apiClient})
      : _productService = ProductService(apiClient: apiClient);

  // ── State ───────────────────────────────────────────────────────────────────
  List<ProductFamily> _familyList = [];
  List<ProductSKU> _skuList = [];
  List<ProductCategory> _categories = [];
  List<MeasurementUnit> _units = [];
  List<PackageType> _packages = [];
  List<Pricing> _pricingList = [];
  ProductFamily? _selectedFamily;
  ProductSKU? _selectedSKU;
  bool _isLoading = false;
  String? _error;

  // Pagination
  int _familyPage = 1;
  bool _hasMoreFamilies = true;
  int _skuPage = 1;
  bool _hasMoreSKUs = true;
  static const int _pageSize = 20;

  // ── Getters ─────────────────────────────────────────────────────────────────
  List<ProductFamily> get familyList => _familyList;
  List<ProductSKU> get skuList => _skuList;
  List<ProductCategory> get categories => _categories;
  List<MeasurementUnit> get units => _units;
  List<PackageType> get packages => _packages;
  List<Pricing> get pricingList => _pricingList;
  ProductFamily? get selectedFamily => _selectedFamily;
  ProductSKU? get selectedSKU => _selectedSKU;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get hasMoreFamilies => _hasMoreFamilies;
  bool get hasMoreSKUs => _hasMoreSKUs;

  int get totalFamilies => _familyList.length;
  int get activeFamilies => _familyList.where((f) => f.status == EntityStatus.active).length;
  int get totalSKUs => _skuList.length;
  int get activeSKUs => _skuList.where((s) => s.status == EntityStatus.active).length;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String? v) {
    _error = v;
    notifyListeners();
  }

  // ── Families ────────────────────────────────────────────────────────────────

  Future<void> loadFamilies({String? search, bool refresh = true}) async {
    if (refresh) {
      _familyPage = 1;
      _hasMoreFamilies = true;
    }
    if (!_hasMoreFamilies) return;
    _setLoading(true);
    _setError(null);
    try {
      final page = await _productService.getProductFamilies(
        page: _familyPage,
        limit: _pageSize,
        search: search,
      );
      if (refresh) {
        _familyList = page;
      } else {
        _familyList = [..._familyList, ...page];
      }
      _hasMoreFamilies = page.length == _pageSize;
      if (_hasMoreFamilies) _familyPage++;
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (_) {
      _setError('Unable to load product families');
      _setLoading(false);
    }
  }

  Future<void> loadMoreFamilies({String? search}) =>
      loadFamilies(search: search, refresh: false);

  Future<String?> createFamily({
    required String name,
    String? description,
    required String categoryId,
  }) async {
    _setError(null);
    try {
      final req = ProductFamilyCreateRequest(
        name: name,
        description: description,
        categoryId: categoryId,
      );
      final family = await _productService.createProductFamily(req);
      _familyList.insert(0, family);
      notifyListeners();
      return null;
    } on DuplicateException {
      return 'A family with this name already exists';
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create family';
    }
  }

  Future<String?> updateFamily(String id, Map<String, dynamic> data) async {
    _setError(null);
    try {
      final updated = await _productService.updateProductFamily(id, data);
      final idx = _familyList.indexWhere((f) => f.id == id);
      if (idx != -1) {
        _familyList[idx] = updated;
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update family';
    }
  }

  Future<String?> archiveFamily(String id) async {
    _setError(null);
    try {
      await _productService.archiveProductFamily(id);
      await loadFamilies();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to archive family';
    }
  }

  Future<String?> activateFamily(String id) async {
    _setError(null);
    try {
      await _productService.activateProductFamily(id);
      await loadFamilies();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to activate family';
    }
  }

  Future<String?> deactivateFamily(String id) async {
    _setError(null);
    try {
      await _productService.deactivateProductFamily(id);
      await loadFamilies();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to deactivate family';
    }
  }

  Future<String?> restoreFamily(String id) async {
    _setError(null);
    try {
      await _productService.restoreProductFamily(id);
      await loadFamilies();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to restore family';
    }
  }

  // ── SKUs ────────────────────────────────────────────────────────────────────

  Future<void> loadSKUs({String? search, String? familyId, bool refresh = true}) async {
    if (refresh) {
      _skuPage = 1;
      _hasMoreSKUs = true;
    }
    if (!_hasMoreSKUs) return;
    _setLoading(true);
    _setError(null);
    try {
      final page = await _productService.getProductSKUs(
        page: _skuPage,
        limit: _pageSize,
        search: search,
        familyId: familyId,
      );
      if (refresh) {
        _skuList = page;
      } else {
        _skuList = [..._skuList, ...page];
      }
      _hasMoreSKUs = page.length == _pageSize;
      if (_hasMoreSKUs) _skuPage++;
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (_) {
      _setError('Unable to load products');
      _setLoading(false);
    }
  }

  Future<void> loadMoreSKUs({String? search, String? familyId}) =>
      loadSKUs(search: search, familyId: familyId, refresh: false);

  Future<void> loadSKU(String id) async {
    try {
      final sku = await _productService.getProductSKU(id);
      final idx = _skuList.indexWhere((s) => s.id == id);
      if (idx != -1) {
        _skuList[idx] = sku;
      } else {
        _skuList.insert(0, sku);
      }
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    }
  }

  Future<String?> createSKU(ProductSKUCreateRequest req) async {
    _setError(null);
    try {
      final sku = await _productService.createProductSKU(req);
      _skuList.insert(0, sku);
      notifyListeners();
      return null;
    } on DuplicateException {
      return 'A SKU with this name already exists';
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create SKU';
    }
  }

  Future<String?> updateSKU(String id, Map<String, dynamic> data) async {
    _setError(null);
    try {
      final updated = await _productService.updateProductSKU(id, data);
      final idx = _skuList.indexWhere((s) => s.id == id);
      if (idx != -1) {
        _skuList[idx] = updated;
        notifyListeners();
      }
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update SKU';
    }
  }

  Future<String?> archiveSKU(String id) async {
    _setError(null);
    try {
      final updated = await _productService.archiveProductSKU(id);
      final idx = _skuList.indexWhere((s) => s.id == id);
      if (idx != -1) _skuList[idx] = updated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to archive SKU';
    }
  }

  Future<String?> activateSKU(String id) async {
    _setError(null);
    try {
      final updated = await _productService.activateProductSKU(id);
      final idx = _skuList.indexWhere((s) => s.id == id);
      if (idx != -1) _skuList[idx] = updated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to activate SKU';
    }
  }

  Future<String?> deactivateSKU(String id) async {
    _setError(null);
    try {
      final updated = await _productService.deactivateProductSKU(id);
      final idx = _skuList.indexWhere((s) => s.id == id);
      if (idx != -1) _skuList[idx] = updated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to deactivate SKU';
    }
  }

  Future<String?> restoreSKU(String id) async {
    _setError(null);
    try {
      final updated = await _productService.restoreProductSKU(id);
      final idx = _skuList.indexWhere((s) => s.id == id);
      if (idx != -1) _skuList[idx] = updated;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to restore SKU';
    }
  }

  // ── Reference Data ──────────────────────────────────────────────────────────

  Future<void> loadCategories() async {
    try {
      _categories = await _productService.getProductCategories();
      notifyListeners();
    } on ApiException catch (_) {}
  }

  Future<void> loadUnits() async {
    try {
      _units = await _productService.getMeasurementUnits();
      notifyListeners();
    } on ApiException catch (_) {}
  }

  Future<void> loadPackages() async {
    try {
      _packages = await _productService.getPackageTypes();
      notifyListeners();
    } on ApiException catch (_) {}
  }

  Future<String?> createUnit(MeasurementUnitCreateRequest req) async {
    try {
      final unit = await _productService.createMeasurementUnit(req);
      _units.insert(0, unit);
      notifyListeners();
      return null;
    } on DuplicateException {
      return 'A unit with this code already exists';
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create unit';
    }
  }

  Future<String?> createPackage(PackageTypeCreateRequest req) async {
    try {
      final pkg = await _productService.createPackageType(req);
      _packages.insert(0, pkg);
      notifyListeners();
      return null;
    } on DuplicateException {
      return 'A package type with this code already exists';
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create package type';
    }
  }

  Future<String?> createCategory(ProductCategoryCreateRequest req) async {
    try {
      final cat = await _productService.createProductCategory(req);
      _categories.insert(0, cat);
      notifyListeners();
      return null;
    } on DuplicateException {
      return 'A category with this code already exists';
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create category';
    }
  }

  // ── Pricing ─────────────────────────────────────────────────────────────────

  Future<void> loadPricing(String skuId) async {
    try {
      _pricingList = await _productService.getPricing(skuId);
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    }
  }

  Future<String?> updatePricing(String skuId, PricingUpdateRequest req) async {
    _setError(null);
    try {
      await _productService.updatePricing(skuId, req);
      await loadPricing(skuId);
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update pricing';
    }
  }

  // ── Search ──────────────────────────────────────────────────────────────────

  Future<List<ProductFamily>> searchFamilies(String query) async {
    try {
      return await _productService.getProductFamilies(search: query);
    } catch (_) {
      return [];
    }
  }

  Future<List<ProductSKU>> searchSKUs(String query) async {
    try {
      return await _productService.getProductSKUs(search: query);
    } catch (_) {
      return [];
    }
  }
}
