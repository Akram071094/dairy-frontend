import 'package:flutter/foundation.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/recommendations/services/recommendation_service.dart';
import 'package:dairy_frontend/features/recommendations/models/recommendation_models.dart';

class RecommendationProvider extends ChangeNotifier {
  final RecommendationService _service;

  RecommendationProvider({required RecommendationService service})
      : _service = service;

  List<RecommendationDomainInfo> _domains = [];
  RecommendationResponse? _currentResponse;
  bool _isLoading = false;
  String? _error;

  List<RecommendationDomainInfo> get domains => _domains;
  RecommendationResponse? get currentResponse => _currentResponse;
  List<RecommendationItem> get recommendations =>
      _currentResponse?.recommendations ?? [];
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String? v) {
    _error = v;
    notifyListeners();
  }

  Future<void> loadDomains() async {
    try {
      _domains = await _service.listDomains();
      notifyListeners();
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (_) {
      _setError('Unable to load recommendation domains');
    }
  }

  Future<void> generateRecommendations({
    required String organizationId,
    String domain = 'stock',
    int topN = 10,
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      _currentResponse = await _service.generateRecommendations(
        organizationId: organizationId,
        domain: domain,
        topN: topN,
      );
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (_) {
      _setError('Unable to generate recommendations');
      _setLoading(false);
    }
  }

  Future<void> loadStoredRecommendations({
    required String organizationId,
    String domain = 'stock',
  }) async {
    _setLoading(true);
    _setError(null);
    try {
      _currentResponse = await _service.getStoredRecommendations(
        organizationId: organizationId,
        domain: domain,
      );
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (_) {
      _setError('Unable to load stored recommendations');
      _setLoading(false);
    }
  }

  void clear() {
    _currentResponse = null;
    _error = null;
    notifyListeners();
  }
}