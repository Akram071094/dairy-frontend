import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/execution/models/execution_models.dart';
import 'package:dairy_frontend/features/execution/services/execution_service.dart';

class ExecutionProvider with ChangeNotifier {
  final ExecutionService _service;

  Execution? _currentExecution;
  List<ExecutionVisit> _visits = [];
  ExecutionSummary? _summary;
  Map<String, dynamic>? _myExecution;
  bool _isLoading = false;
  String? _error;

  ExecutionProvider({required ExecutionService service}) : _service = service;

  Execution? get currentExecution => _currentExecution;
  List<ExecutionVisit> get visits => _visits;
  ExecutionSummary? get summary => _summary;
  Map<String, dynamic>? get myExecution => _myExecution;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadMyExecution() async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _myExecution = await _service.getMyExecution();
      final executionId = _myExecution?['execution']?['id']?.toString();
      if (executionId != null) {
        await loadExecution(executionId);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadExecution(String executionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentExecution = await _service.getExecution(executionId);
      await loadVisits(executionId);
      await loadSummary(executionId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadVisits(String executionId, {String? status}) async {
    try {
      _visits = await _service.getVisits(executionId, status: status);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> loadSummary(String executionId) async {
    try {
      _summary = await _service.getExecutionSummary(executionId);
      notifyListeners();
    } catch (e) {
      _error = e.toString();
      notifyListeners();
    }
  }

  Future<void> startExecution(String manifestId, {String? deliverySession}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentExecution = await _service.startExecution(manifestId, deliverySession: deliverySession);
      if (_currentExecution != null) {
        await loadVisits(_currentExecution!.id);
      }
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeExecution(String executionId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _currentExecution = await _service.completeExecution(executionId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> startVisit(String executionId, String visitId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.startVisit(executionId, visitId);
      await loadVisits(executionId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> completeVisit(String executionId, String visitId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.completeVisit(executionId, visitId);
      await loadVisits(executionId);
      await loadSummary(executionId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> skipVisit(String executionId, String visitId, {String? reason}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      await _service.skipVisit(executionId, visitId, reason: reason);
      await loadVisits(executionId);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clear() {
    _currentExecution = null;
    _visits.clear();
    _summary = null;
    _myExecution = null;
    notifyListeners();
  }
}
