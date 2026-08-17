import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/inventory/models/inventory_models.dart';
import 'package:dairy_frontend/features/inventory/services/inventory_service.dart';

class InventoryProvider with ChangeNotifier {
  final InventoryService _service;

  List<Inventory> _items = [];
  Inventory? _selectedItem;
  InventorySummary? _summary;
  List<StockMovement> _movements = [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _limit = 20;
  bool? _lowStockFilter;
  String? _categoryIdFilter;

  InventoryProvider({required InventoryService service}) : _service = service;

  List<Inventory> get items => _items;
  Inventory? get selectedItem => _selectedItem;
  InventorySummary? get summary => _summary;
  List<StockMovement> get movements => _movements;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get page => _page;
  bool? get lowStockFilter => _lowStockFilter;
  String? get categoryIdFilter => _categoryIdFilter;

  Future<void> loadInventory({bool? lowStock, String? categoryId, bool refresh = false}) async {
    if (refresh) _page = 1;
    _isLoading = true;
    _error = null;
    _lowStockFilter = lowStock;
    _categoryIdFilter = categoryId;
    notifyListeners();

    try {
      _items = await _service.getInventoryList(
        page: _page,
        limit: _limit,
        categoryId: categoryId,
        lowStock: lowStock,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadSummary() async {
    try {
      _summary = await _service.getInventorySummary();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadItemDetail(String skuId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _selectedItem = await _service.getInventory(skuId);
      await loadMovements(skuId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMovements(String skuId) async {
    try {
      _movements = await _service.getStockMovements(skuId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> adjustStock(String skuId, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.adjustStock(skuId, data);
      await loadItemDetail(skuId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSelected() {
    _selectedItem = null;
    _movements.clear();
    notifyListeners();
  }
}
