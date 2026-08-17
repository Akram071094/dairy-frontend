import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/memory/models/memory_models.dart';
import 'package:dairy_frontend/features/memory/services/memory_service.dart';

class MemoryProvider with ChangeNotifier {
  final MemoryService _service;

  List<BusinessObservation> _observations = [];
  List<BusinessPattern> _patterns = [];
  List<ManagerDecision> _decisions = [];
  List<Map<String, dynamic>> _knowledgeList = [];
  String? _searchQuery;
  bool _isLoading = false;
  String? _error;

  MemoryProvider({required MemoryService service}) : _service = service;

  List<BusinessObservation> get observations => _observations;
  List<BusinessPattern> get patterns => _patterns;
  List<ManagerDecision> get decisions => _decisions;
  List<Map<String, dynamic>> get knowledgeList => _knowledgeList;
  String? get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get error => _error;

  Future<void> loadObservations({String? entityType, String? entityId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _observations = await _service.getObservations(entityType: entityType, entityId: entityId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadPatterns({String? entityType, String? entityId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _patterns = await _service.getPatterns(entityType: entityType, entityId: entityId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadDecisions({String? entityType, String? entityId}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    try {
      _decisions = await _service.getDecisions(entityType: entityType, entityId: entityId);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> searchKnowledge(String query) async {
    _isLoading = true;
    _error = null;
    _searchQuery = query;
    notifyListeners();
    try {
      _knowledgeList = await _service.searchKnowledge(query);
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  void clearSearch() {
    _searchQuery = null;
    _knowledgeList.clear();
    notifyListeners();
  }
}
