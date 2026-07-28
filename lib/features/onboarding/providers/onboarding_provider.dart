import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/onboarding/models/organization_model.dart';
import 'package:dairy_frontend/features/onboarding/models/onboarding_status.dart';
import 'package:dairy_frontend/features/onboarding/services/onboarding_service.dart';

class OnboardingProvider extends ChangeNotifier {
  final OnboardingService _service;
  final FlutterSecureStorage _storage;

  OnboardingStatus? _status;
  OrganizationModel? _organization;
  bool _isLoading = false;
  String? _error;

  OnboardingProvider(ApiClient apiClient, {FlutterSecureStorage? storage})
      : _service = OnboardingService(apiClient),
        _storage = storage ?? const FlutterSecureStorage();

  OnboardingStatus? get status => _status;
  OrganizationModel? get organization => _organization;
  bool get isLoading => _isLoading;
  String? get error => _error;

  void _setLoading(bool v) {
    _isLoading = v;
    notifyListeners();
  }

  void _setError(String? e) {
    _error = e;
    notifyListeners();
  }

  Future<void> loadStatus(String orgId) async {
    _setLoading(true);
    _setError(null);
    try {
      _status = await _service.getOnboardingStatus(orgId);
      _organization = await _service.getOrganization(orgId);
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Unable to load onboarding status');
    } finally {
      _setLoading(false);
    }
  }

  /// Creates a new org or falls back gracefully.
  /// Returns the org ID on success.
  Future<String> createOrg(OrganizationCreateRequest request) async {
    _setLoading(true);
    _setError(null);
    try {
      final org = await _service.createOrganization(request);
      _organization = org;
      // Use FlutterSecureStorage — consistent with AuthProvider.
      await _storage.write(key: AppConstants.currentOrgIdKey, value: org.id);
      await _storage.write(key: AppConstants.businessCodeKey, value: org.businessCode);
      return org.id;
    } on ApiException catch (e) {
      _setError(e.message);
      rethrow;
    } catch (e) {
      _setError('Unable to create organisation');
      rethrow;
    } finally {
      _setLoading(false);
    }
  }

  /// Saves (or updates) the business profile for [orgId].
  /// Calls POST on first submission; falls back to PATCH on 409.
  Future<void> saveProfile(String orgId, BusinessProfileRequest request) async {
    _setLoading(true);
    _setError(null);
    try {
      try {
        await _service.createBusinessProfile(orgId, request);
      } on DuplicateException {
        await _service.updateBusinessProfile(orgId, request);
      }
      await loadStatus(orgId);
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Unable to save business profile');
    } finally {
      _setLoading(false);
    }
  }

  /// Saves (or updates) branding for [orgId].
  Future<void> saveBranding(String orgId, BrandingRequest request) async {
    _setLoading(true);
    _setError(null);
    try {
      try {
        await _service.createBranding(orgId, request);
      } on DuplicateException {
        await _service.updateBranding(orgId, request);
      }
      await loadStatus(orgId);
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Unable to save branding');
    } finally {
      _setLoading(false);
    }
  }

  /// Saves (or updates) preferences for [orgId].
  Future<void> savePreferences(String orgId, PreferencesRequest request) async {
    _setLoading(true);
    _setError(null);
    try {
      try {
        await _service.createPreferences(orgId, request);
      } on DuplicateException {
        await _service.updatePreferences(orgId, request);
      }
      await loadStatus(orgId);
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Unable to save preferences');
    } finally {
      _setLoading(false);
    }
  }

  Future<void> activateOrg(String orgId) async {
    _setLoading(true);
    _setError(null);
    try {
      await _service.activateOrganization(orgId);
      _status = await _service.getOnboardingStatus(orgId);
      // Mark the business as active in secure storage so login redirect works.
      final bCode = await _storage.read(key: AppConstants.businessCodeKey);
      if (bCode != null) {
        await _storage.write(key: AppConstants.businessCodeKey, value: bCode);
      }
    } on ApiException catch (e) {
      _setError(e.message);
    } catch (e) {
      _setError('Unable to activate organisation');
    } finally {
      _setLoading(false);
    }
  }
}
