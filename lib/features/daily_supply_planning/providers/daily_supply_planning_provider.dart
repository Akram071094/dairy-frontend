import 'package:flutter/material.dart';
import 'package:dairy_frontend/features/daily_supply_planning/models/planning_models.dart';
import 'package:dairy_frontend/features/daily_supply_planning/services/planning_service.dart';

class DailySupplyPlanningProvider with ChangeNotifier {
  final PlanningService planningService;
  
  List<PlanningBatch> _planningBatches = [];
  List<DeliveryManifest> _deliveryManifests = [];
  final List<PlanningException> _exceptions = [];
  bool _isLoading = false;
  String? _error;
  String? _selectedPlanningBatchId;
  String? _selectedManifestId;
  PlanningSummary? _selectedSummary;
  PlanningBatch? _selectedBatch;
  DateTime? _selectedPlanningDate;
  String? _selectedPlanningSession;
  
  DailySupplyPlanningProvider({required PlanningService service}) : planningService = service;
  
  List<PlanningBatch> get planningBatches => _planningBatches;
  List<DeliveryManifest> get deliveryManifests => _deliveryManifests;
  List<PlanningException> get exceptions => _exceptions;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get selectedPlanningBatchId => _selectedPlanningBatchId;
  String? get selectedManifestId => _selectedManifestId;
  PlanningSummary? get selectedSummary => _selectedSummary;
  PlanningBatch? get selectedBatch => _selectedBatch;
  DateTime? get selectedPlanningDate => _selectedPlanningDate;
  String? get selectedPlanningSession => _selectedPlanningSession;
  
  Future<void> loadPlanningBatches({
    DateTime? planningDate,
    String? planningSession,
    String? status,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final batches = await planningService.listPlanningBatches(
        planningDate: planningDate,
        planningSession: planningSession,
        status: status,
      );
      _planningBatches = batches;
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> generateDailyManifest({
    required DateTime planningDate,
    required String planningSession,
    String? notes,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final request = GeneratePlanningRequest(
        planningDate: planningDate,
        planningSession: planningSession,
        notes: notes,
      );
      await planningService.generateDailyManifest(request);
      // After generation, refresh the planning batches
      await loadPlanningBatches(planningDate: planningDate, planningSession: planningSession);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> reviewPlanningBatch(String id, {String? notes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final request = ReviewPlanningRequest(notes: notes);
      await planningService.reviewDailyManifest(id, request: request);
      await _reloadBatchesAndDetail(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> approvePlanningBatch(String id, {String? notes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final request = ApprovePlanningRequest(notes: notes);
      await planningService.approveDailyManifest(id, request: request);
      await _reloadBatchesAndDetail(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> regeneratePlanningBatch(String id, {String? notes}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final request = RegeneratePlanningRequest(notes: notes);
      await planningService.regenerateDailyManifest(id, request: request);
      await _reloadBatchesAndDetail(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> cancelPlanningBatch(String id, String reason) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final request = CancelPlanningRequest(reason: reason);
      await planningService.cancelDailyPlanning(id, request: request);
      await _reloadBatchesAndDetail(id);
    } catch (e) {
      _error = e.toString();
      notifyListeners();
      rethrow;
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _reloadBatchesAndDetail(String id) async {
    try {
      await loadPlanningBatches();
    } catch (_) {}
    try {
      await loadPlanningBatchDetail(id);
    } catch (_) {}
  }
  
  Future<void> modifyManifestItem(String manifestId, String itemId, {
    String? batchId,
    double? modifiedQuantity,
    String? modificationReason,
  }) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final request = ModifyManifestItemRequest(
        modifiedQuantity: modifiedQuantity,
        modificationReason: modificationReason,
      );
      await planningService.modifyManifestItem(manifestId, itemId, request: request);
      if (batchId != null) {
        await loadPlanningBatchDetail(batchId);
      } else {
        await loadManifestDetails(manifestId);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> resolveException(String id, String resolutionNotes) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      final request = ResolveExceptionRequest(resolutionNotes: resolutionNotes);
      await planningService.resolveException(id, request);
      if (_selectedPlanningBatchId != null) {
        await loadPlanningBatchDetail(_selectedPlanningBatchId!);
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

  Future<void> loadPlanningBatchDetail(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _selectedPlanningBatchId = id;
      try {
        _selectedBatch = await planningService.getPlanningBatch(id);
      } catch (e) {
        _error = e.toString();
      }
      try {
        _deliveryManifests = [await planningService.getManifest(id)];
      } catch (e) {
        _error = e.toString();
      }
      try {
        _selectedSummary = await planningService.getPlanningSummary(id);
      } catch (e) {
        _error = e.toString();
      }
      try {
        _exceptions
          ..clear()
          ..addAll(await planningService.getPlanningExceptions(id));
      } catch (e) {
        _error = e.toString();
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadManifestDetails(String manifestId) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final manifest = await planningService.getManifest(manifestId);
      _selectedManifestId = manifestId;
      _deliveryManifests = [manifest];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  Future<void> loadPlanningBatchDetails(String id) async {
    _isLoading = true;
    _error = null;
    notifyListeners();
    
    try {
      final batch = await planningService.getPlanningBatch(id);
      _selectedPlanningBatchId = id;
      _planningBatches = [batch];
    } catch (e) {
      _error = e.toString();
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }
  
  void setSelectedPlanningDate(DateTime date) {
    _selectedPlanningDate = date;
    notifyListeners();
  }
  
  void setSelectedPlanningSession(String session) {
    _selectedPlanningSession = session;
    notifyListeners();
  }
  
  void clearSelectedBatch() {
    _selectedPlanningBatchId = null;
    _selectedManifestId = null;
    _planningBatches.clear();
    _deliveryManifests.clear();
    _exceptions.clear();
    _selectedPlanningDate = null;
    _selectedPlanningSession = null;
    notifyListeners();
  }
}
