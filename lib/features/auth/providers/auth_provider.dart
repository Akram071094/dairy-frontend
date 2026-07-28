import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:dairy_frontend/core/constants/app_constants.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/auth/models/auth_models.dart';
import 'package:dairy_frontend/features/auth/services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  final FlutterSecureStorage _storage;

  UserModel? _currentUser;
  String? _accessToken;
  bool _isLoading = false;
  String? _error;
  String? _organizationId;
  String? _businessCode;
  bool _hasActiveOrg = false;

  AuthProvider({
    required AuthService authService,
    FlutterSecureStorage? storage,
  })  : _authService = authService,
        _storage = storage ?? const FlutterSecureStorage();

  UserModel? get currentUser => _currentUser;
  String? get accessToken => _accessToken;
  bool get isLoading => _isLoading;
  String? get error => _error;
  String? get organizationId => _organizationId;
  String? get businessCode => _businessCode;
  bool get isAuthenticated => _accessToken != null && _currentUser != null;

  /// True if the logged-in user has a fully active (onboarded) organisation.
  bool get hasActiveOrg => _hasActiveOrg;

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String? value) {
    _error = value;
    notifyListeners();
  }

  Future<void> signup(SignupRequest request) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _authService.signup(request);
      await _storeTokens(response.accessToken, response.refreshToken);
      _accessToken = response.accessToken;
      _currentUser = response.user;
      await _storeOrgInfo(response.organization);
      await _fetchPermissions();
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
    }
  }

  Future<void> login(LoginRequest request) async {
    _setLoading(true);
    _setError(null);
    try {
      final response = await _authService.login(request);
      await _storeTokens(response.accessToken, response.refreshToken);
      _accessToken = response.accessToken;
      _currentUser = response.user;
      await _storeOrgInfo(response.organization);
      await _fetchPermissions();
      _setLoading(false);
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
    } catch (e) {
      _setError('An unexpected error occurred');
      _setLoading(false);
    }
  }

  Future<void> checkAuth() async {
    _setLoading(true);
    _setError(null);
    try {
      final token = await _storage.read(key: AppConstants.accessTokenKey);
      if (token == null || token.isEmpty) {
        _accessToken = null;
        _currentUser = null;
        _setLoading(false);
        return;
      }
      _accessToken = token;
      final user = await _authService.getMe();
      _currentUser = user;
      _organizationId = await _storage.read(key: AppConstants.currentOrgIdKey);
      _businessCode = await _storage.read(key: AppConstants.businessCodeKey);
      _hasActiveOrg = _businessCode != null && _businessCode!.isNotEmpty;
      await _fetchPermissions();
      _setLoading(false);
    } on DioException catch (_) {
      await _clearAuth();
      _setLoading(false);
    } on ApiException catch (_) {
      await _clearAuth();
      _setLoading(false);
    } catch (e) {
      await _clearAuth();
      _setLoading(false);
    }
  }

  final List<String> _permissions = [];
  List<String> get permissions => _permissions;
  
  bool hasPermission(String permission) {
    return _permissions.contains(permission);
  }

  Future<void> _fetchPermissions() async {
    try {
      final perms = await _authService.getMyPermissions();
      _permissions.clear();
      _permissions.addAll(perms);
    } catch (e) {
      _permissions.clear();
    }
  }

  Future<void> logout() async {
    _setLoading(true);
    try {
      await _authService.logout();
    } catch (_) {}
    await _clearAuth();
    _setLoading(false);
  }

  Future<String?> changePassword(String currentPassword, String newPassword) async {
    _setLoading(true);
    _setError(null);
    try {
      await _authService.changePassword(currentPassword, newPassword);
      _setLoading(false);
      return null;
    } on ApiException catch (e) {
      _setError(e.message);
      _setLoading(false);
      return e.message;
    } catch (e) {
      _setError('Failed to change password');
      _setLoading(false);
      return 'Failed to change password';
    }
  }

  Future<void> refreshToken() async {
    final currentRefresh = await _storage.read(key: AppConstants.refreshTokenKey);
    if (currentRefresh == null || currentRefresh.isEmpty) return;

    try {
      final response = await _authService.refreshToken(currentRefresh);
      if (response['access_token'] != null) {
        _accessToken = response['access_token'];
        await _storage.write(key: AppConstants.accessTokenKey, value: _accessToken);
        if (response['refresh_token'] != null && response['refresh_token'].isNotEmpty) {
          await _storage.write(key: AppConstants.refreshTokenKey, value: response['refresh_token']);
        }
      }
    } catch (e) {
      // If refresh fails, we don't necessarily log them out instantly unless it's a 401, 
      // but typical pattern is silently failing or letting checkAuth handle it next time.
    }
  }

  /// Called by OnboardingProvider after org creation / activation so auth
  /// layer stays in sync without requiring a full re-login.
  Future<void> updateOrgCredentials({
    required String orgId,
    required String businessCode,
    bool isActive = false,
  }) async {
    _organizationId = orgId;
    _businessCode = businessCode;
    _hasActiveOrg = isActive;
    await _storage.write(key: AppConstants.currentOrgIdKey, value: orgId);
    await _storage.write(key: AppConstants.businessCodeKey, value: businessCode);
    notifyListeners();
  }

  Future<void> _storeOrgInfo(OrganizationBrief? org) async {
    if (org != null) {
      _organizationId = org.id;
      _businessCode = org.businessCode;
      _hasActiveOrg = org.status == 'active';
      await _storage.write(key: AppConstants.currentOrgIdKey, value: org.id);
      await _storage.write(key: AppConstants.businessCodeKey, value: org.businessCode);
    }
  }

  Future<void> _storeTokens(String accessToken, String refreshToken) async {
    await _storage.write(key: AppConstants.accessTokenKey, value: accessToken);
    await _storage.write(key: AppConstants.refreshTokenKey, value: refreshToken);
  }

  Future<void> _clearAuth() async {
    await _storage.delete(key: AppConstants.accessTokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
    await _storage.delete(key: AppConstants.currentOrgIdKey);
    await _storage.delete(key: AppConstants.businessCodeKey);
    _accessToken = null;
    _currentUser = null;
    _organizationId = null;
    _businessCode = null;
    _hasActiveOrg = false;
    _error = null;
    notifyListeners();
  }
}
