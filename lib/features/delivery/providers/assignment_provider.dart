import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/delivery/models/delivery_models.dart';
import 'package:dairy_frontend/features/delivery/services/delivery_service.dart';

class AssignmentProvider with ChangeNotifier {
  final DeliveryService _service;

  List<ManifestAssignment> _assignments = [];
  ManifestAssignment? _selectedAssignment;
  List<AssignmentHistory> _history = [];
  List<AssignmentActivity> _activity = [];
  bool _isLoading = false;
  String? _error;
  int _page = 1;
  int _totalPages = 1;
  String? _statusFilter;
  String? _sessionFilter;

  AssignmentProvider({required DeliveryService service}) : _service = service;

  List<ManifestAssignment> get assignments => _assignments;
  ManifestAssignment? get selectedAssignment => _selectedAssignment;
  List<AssignmentHistory> get history => _history;
  List<AssignmentActivity> get activity => _activity;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get page => _page;
  int get totalPages => _totalPages;
  String? get statusFilter => _statusFilter;
  String? get sessionFilter => _sessionFilter;

  Future<void> loadAssignments({String? status, String? session, bool refresh = false}) async {
    if (refresh) _page = 1;
    _isLoading = true;
    _error = null;
    _statusFilter = status;
    _sessionFilter = session;
    notifyListeners();

    try {
      _assignments = await _service.getAssignments(
        status: status,
        session: session,
        page: _page,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadMyAssignments({String? status, String? session}) async {
    _isLoading = true;
    _error = null;
    _statusFilter = status;
    _sessionFilter = session;
    notifyListeners();

    try {
      _assignments = await _service.getMyAssignments(
        status: status,
        session: session,
      );
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadAssignmentDetail(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedAssignment = await _service.getAssignment(id);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadHistory(String id) async {
    try {
      _history = await _service.getAssignmentHistory(id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadActivity(String id) async {
    try {
      _activity = await _service.getAssignmentActivity(id);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> assignManifest(String manifestId, String staffId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.assignManifest(manifestId, staffId);
      await loadAssignments(status: _statusFilter, session: _sessionFilter, refresh: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> acceptAssignment(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.acceptAssignment(id);
      await loadAssignmentDetail(id);
      await loadAssignments(status: _statusFilter, session: _sessionFilter, refresh: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> rejectAssignment(String id, {String? reason}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.rejectAssignment(id, reason: reason);
      await loadAssignmentDetail(id);
      await loadAssignments(status: _statusFilter, session: _sessionFilter, refresh: true);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startAssignment(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.startAssignment(id);
      await loadAssignmentDetail(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeAssignment(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.completeAssignment(id);
      await loadAssignmentDetail(id);
      await loadAssignments(status: _statusFilter, session: _sessionFilter, refresh: true);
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
    _selectedAssignment = null;
    _history.clear();
    _activity.clear();
    notifyListeners();
  }
}
