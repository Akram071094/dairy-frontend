import 'package:flutter/foundation.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/supply_config/models/supply_config_models.dart';
import 'package:dairy_frontend/features/supply_config/services/supply_config_service.dart';

class SupplyConfigProvider extends ChangeNotifier {
  final SupplyConfigService _service;

  SupplyConfigProvider({required SupplyConfigService supplyConfigService})
      : _service = supplyConfigService;

  // ---------------------------------------------------------------------------
  // State
  // ---------------------------------------------------------------------------

  SupplyConfiguration? _configuration;
  List<StandingOrder> _standingOrders = [];
  List<DailyOrder> _dailyOrders = [];
  List<SupplyHistory> _history = [];

  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _error;

  String? _retailerId;

  SupplyConfiguration? get configuration => _configuration;
  List<StandingOrder> get standingOrders => _standingOrders;
  List<DailyOrder> get dailyOrders => _dailyOrders;
  List<SupplyHistory> get history => _history;
  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get error => _error;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setSubmitting(bool v) {
    _isSubmitting = v;
    notifyListeners();
  }

  void _setError(String? v) {
    _error = v;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  // ---------------------------------------------------------------------------
  // Loaders
  // ---------------------------------------------------------------------------

  Future<void> loadAll(String retailerId) async {
    _retailerId = retailerId;
    _setLoading(true);
    _setError(null);
    try {
      _configuration = await _service.getSupplyConfiguration(retailerId);
    } on NotFoundException {
      _configuration = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load supply configuration';
    }
    await _loadOrdersAndHistory();
    _setLoading(false);
  }

  Future<void> _loadOrdersAndHistory() async {
    final retailerId = _retailerId;
    if (retailerId == null) return;
    try {
      _standingOrders = await _service.listStandingOrders(retailerId);
    } on ApiException catch (e) {
      _error ??= e.message;
    } catch (_) {}
    try {
      _dailyOrders = await _service.listDailyOrders(retailerId);
    } on ApiException catch (e) {
      _error ??= e.message;
    } catch (_) {}
    try {
      _history = await _service.listSupplyHistory(retailerId);
    } on ApiException catch (e) {
      _error ??= e.message;
    } catch (_) {}
  }

  Future<void> reloadConfiguration() async {
    final retailerId = _retailerId;
    if (retailerId == null) return;
    _setLoading(true);
    _setError(null);
    try {
      _configuration = await _service.getSupplyConfiguration(retailerId);
    } on NotFoundException {
      _configuration = null;
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = 'Unable to load supply configuration';
    }
    _setLoading(false);
  }

  Future<void> reloadStandingOrders() async {
    final retailerId = _retailerId;
    if (retailerId == null) return;
    try {
      _standingOrders = await _service.listStandingOrders(retailerId);
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {}
  }

  Future<void> reloadDailyOrders() async {
    final retailerId = _retailerId;
    if (retailerId == null) return;
    try {
      _dailyOrders = await _service.listDailyOrders(retailerId);
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {}
  }

  Future<void> reloadHistory() async {
    final retailerId = _retailerId;
    if (retailerId == null) return;
    try {
      _history = await _service.listSupplyHistory(retailerId);
      notifyListeners();
    } on ApiException catch (e) {
      _error = e.message;
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Configuration Actions
  // ---------------------------------------------------------------------------

  Future<String?> createConfiguration(SupplyConfigurationCreateRequest req) async {
    final retailerId = _retailerId;
    if (retailerId == null) return 'Retailer not selected';
    _setSubmitting(true);
    _setError(null);
    try {
      _configuration = await _service.createSupplyConfiguration(retailerId, req);
      notifyListeners();
      await reloadHistory();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create supply configuration';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> updateConfiguration(Map<String, dynamic> data) async {
    final retailerId = _retailerId;
    if (retailerId == null) return 'Retailer not selected';
    _setSubmitting(true);
    _setError(null);
    try {
      _configuration = await _service.updateSupplyConfiguration(retailerId, data);
      notifyListeners();
      await reloadHistory();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update supply configuration';
    } finally {
      _setSubmitting(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Standing Order Actions
  // ---------------------------------------------------------------------------

  Future<String?> createStandingOrder(StandingOrderCreateRequest req) async {
    final retailerId = _retailerId;
    if (retailerId == null) return 'Retailer not selected';
    _setSubmitting(true);
    _setError(null);
    try {
      final order = await _service.createStandingOrder(retailerId, req);
      _standingOrders.insert(0, order);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create standing order';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> updateStandingOrder(String orderId, Map<String, dynamic> data) async {
    _setSubmitting(true);
    _setError(null);
    try {
      final order = await _service.updateStandingOrder(orderId, data);
      final idx = _standingOrders.indexWhere((o) => o.id == orderId);
      if (idx >= 0) _standingOrders[idx] = order;
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to update standing order';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> deleteStandingOrder(String orderId) async {
    _setSubmitting(true);
    _setError(null);
    try {
      await _service.deleteStandingOrder(orderId);
      _standingOrders.removeWhere((o) => o.id == orderId);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to delete standing order';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> suspendStandingOrder(String orderId, String reason) async {
    _setSubmitting(true);
    _setError(null);
    try {
      await _service.suspendStandingOrder(orderId, reason);
      await reloadStandingOrders();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to suspend standing order';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> resumeStandingOrder(String orderId) async {
    _setSubmitting(true);
    _setError(null);
    try {
      await _service.resumeStandingOrder(orderId);
      await reloadStandingOrders();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to resume standing order';
    } finally {
      _setSubmitting(false);
    }
  }

  // ---------------------------------------------------------------------------
  // Daily Order Actions
  // ---------------------------------------------------------------------------

  Future<String?> createDailyOrder(DailyOrderCreateRequest req) async {
    final retailerId = _retailerId;
    if (retailerId == null) return 'Retailer not selected';
    _setSubmitting(true);
    _setError(null);
    try {
      final order = await _service.createDailyOrder(retailerId, req);
      _dailyOrders.insert(0, order);
      notifyListeners();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to create daily order';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> confirmDailyOrder(String orderId) async {
    _setSubmitting(true);
    _setError(null);
    try {
      await _service.confirmDailyOrder(orderId);
      await reloadDailyOrders();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to confirm daily order';
    } finally {
      _setSubmitting(false);
    }
  }

  Future<String?> cancelDailyOrder(String orderId, String reason) async {
    _setSubmitting(true);
    _setError(null);
    try {
      await _service.cancelDailyOrder(orderId, reason);
      await reloadDailyOrders();
      return null;
    } on ApiException catch (e) {
      return e.message;
    } catch (_) {
      return 'Unable to cancel daily order';
    } finally {
      _setSubmitting(false);
    }
  }
}
