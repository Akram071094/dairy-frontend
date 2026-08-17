import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/collections/models/collection_models.dart';
import 'package:dairy_frontend/features/collections/services/collection_service.dart';

class CollectionProvider with ChangeNotifier {
  final CollectionService _service;

  List<Collection> _collections = [];
  List<CollectionException> _exceptions = [];
  List<Outstanding> _outstandingSummary = [];
  List<Credit> _creditSummary = [];
  bool _isLoading = false;
  String? _error;
  String? _statusFilter;
  String? _retailerFilter;

  CollectionProvider({required CollectionService service}) : _service = service;

  List<Collection> get collections => _collections;
  List<CollectionException> get exceptions => _exceptions;
  List<Outstanding> get outstandingSummary => _outstandingSummary;
  List<Credit> get creditSummary => _creditSummary;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get statusFilter => _statusFilter;
  String? get retailerFilter => _retailerFilter;

  Future<void> loadCollections({String? status, String? retailerId}) async {
    _isLoading = true;
    _error = null;
    _statusFilter = status;
    _retailerFilter = retailerId;
    notifyListeners();

    try {
      _collections = await _service.getCollections(
        status: status,
        retailerId: retailerId,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadExceptions({String? status}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _exceptions = await _service.getExceptions(status: status);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadOutstandingSummary() async {
    try {
      _outstandingSummary = await _service.getOutstandingSummary();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadCreditSummary() async {
    try {
      _creditSummary = await _service.getCreditSummary();
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> collectPayment(Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.collectPayment(data);
      await loadCollections(status: _statusFilter, retailerId: _retailerFilter);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> verifyCollection(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.verifyCollection(id);
      await loadCollections(status: _statusFilter, retailerId: _retailerFilter);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resolveException(String id, Map<String, dynamic> data) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.resolveException(id, data);
      await loadExceptions();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearFilters() {
    _statusFilter = null;
    _retailerFilter = null;
    notifyListeners();
  }
}
