import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/retailers/models/retailer_models.dart';

class RetailerService {
  final ApiClient _client;
  RetailerService({required ApiClient apiClient}) : _client = apiClient;

  static const _base = '/api/v1/retailers';

  // ---------------------------------------------------------------------------
  // Core CRUD
  // ---------------------------------------------------------------------------

  Future<List<Retailer>> getRetailers({int? page, int? limit, String? search, String? status}) async {
    try {
      final params = <String, dynamic>{};
      if (page != null) params['page'] = page;
      if (limit != null) params['limit'] = limit;
      if (search != null && search.isNotEmpty) params['search'] = search;
      if (status != null) params['status'] = status;
      final response = await _client.get(_base, queryParameters: params.isNotEmpty ? params : null);
      final data = response.data;
      if (data is List) {
        return data.map((e) => Retailer.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (data is Map && data['data'] is List) {
        return (data['data'] as List).map((e) => Retailer.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Retailer> getRetailer(String id) async {
    try {
      final response = await _client.get('$_base/$id');
      return Retailer.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Retailer> createRetailer(RetailerCreateRequest req) async {
    try {
      final response = await _client.post(_base, data: req.toJson());
      return Retailer.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Retailer> updateRetailer(String id, RetailerUpdateRequest req) async {
    try {
      final response = await _client.patch('$_base/$id', data: req.toJson());
      return Retailer.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archiveRetailer(String id) async {
    try {
      await _client.post('$_base/$id/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activateRetailer(String id) async {
    try {
      await _client.post('$_base/$id/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivateRetailer(String id) async {
    try {
      await _client.post('$_base/$id/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreRetailer(String id) async {
    try {
      await _client.post('$_base/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Retailer>> searchRetailers({required String q, int? page, int? limit}) async {
    try {
      final params = <String, dynamic>{'q': q};
      if (page != null) params['page'] = page;
      if (limit != null) params['limit'] = limit;
      final response = await _client.get('$_base/search', queryParameters: params);
      final data = response.data;
      if (data is List) {
        return data.map((e) => Retailer.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (data is Map && data['data'] is List) {
        return (data['data'] as List).map((e) => Retailer.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Duplicate Check
  // ---------------------------------------------------------------------------

  Future<DuplicateCheckResult> checkDuplicate(Map<String, dynamic> criteria) async {
    try {
      final response = await _client.post('$_base/duplicate-check', data: criteria);
      return DuplicateCheckResult.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Workspace (full detail)
  // ---------------------------------------------------------------------------

  Future<RetailerWorkspace> getWorkspace(String id) async {
    try {
      final response = await _client.get('$_base/$id/workspace');
      final data = response.data;
      if (data is! Map) throw const FormatException('Unexpected response format');
      return RetailerWorkspace.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Contacts
  // ---------------------------------------------------------------------------

  Future<List<RetailerContact>> getContacts(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/contacts');
      final data = response.data;
      if (data is List) {
        return data.map((e) => RetailerContact.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (data is Map && data['data'] is List) {
        return (data['data'] as List).map((e) => RetailerContact.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RetailerContact> getContact(String retailerId, String contactId) async {
    try {
      final response = await _client.get('$_base/$retailerId/contacts/$contactId');
      return RetailerContact.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RetailerContact> addContact(String retailerId, RetailerContactRequest req) async {
    try {
      final response = await _client.post('$_base/$retailerId/contacts', data: req.toJson());
      return RetailerContact.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RetailerContact> updateContact(String retailerId, String contactId, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/$retailerId/contacts/$contactId', data: data);
      return RetailerContact.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivateContact(String retailerId, String contactId) async {
    try {
      await _client.post('$_base/$retailerId/contacts/$contactId/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> setPrimaryContact(String retailerId, String contactId) async {
    try {
      await _client.post('$_base/$retailerId/contacts/$contactId/set-primary');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Addresses
  // ---------------------------------------------------------------------------

  Future<List<RetailerAddress>> getAddresses(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/addresses');
      final data = response.data;
      if (data is List) {
        return data.map((e) => RetailerAddress.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (data is Map && data['data'] is List) {
        return (data['data'] as List).map((e) => RetailerAddress.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RetailerAddress> getAddress(String retailerId, String addressId) async {
    try {
      final response = await _client.get('$_base/$retailerId/addresses/$addressId');
      return RetailerAddress.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RetailerAddress> addAddress(String retailerId, RetailerAddressRequest req) async {
    try {
      final response = await _client.post('$_base/$retailerId/addresses', data: req.toJson());
      return RetailerAddress.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RetailerAddress> updateAddress(String retailerId, String addressId, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/$retailerId/addresses/$addressId', data: data);
      return RetailerAddress.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> setDefaultAddress(String retailerId, String addressId) async {
    try {
      await _client.post('$_base/$retailerId/addresses/$addressId/set-default');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archiveAddress(String retailerId, String addressId) async {
    try {
      await _client.post('$_base/$retailerId/addresses/$addressId/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteAddress(String retailerId, String addressId) async {
    try {
      await _client.delete('$_base/$retailerId/addresses/$addressId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreAddress(String retailerId, String addressId) async {
    try {
      await _client.post('$_base/$retailerId/addresses/$addressId/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Delivery Preferences
  // ---------------------------------------------------------------------------

  Future<DeliveryPreferences> getDeliveryPreferences(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/delivery-preferences');
      return DeliveryPreferences.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<DeliveryPreferences> upsertDeliveryPreferences(String retailerId, DeliveryPreferencesRequest req) async {
    try {
      final response = await _client.post('$_base/$retailerId/delivery-preferences', data: req.toJson());
      return DeliveryPreferences.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> resetDeliveryPreferences(String retailerId) async {
    try {
      await _client.post('$_base/$retailerId/delivery-preferences/reset');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Collection Preferences
  // ---------------------------------------------------------------------------

  Future<CollectionPreferences> getCollectionPreferences(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/collection-preferences');
      return CollectionPreferences.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<CollectionPreferences> upsertCollectionPreferences(String retailerId, CollectionPreferencesRequest req) async {
    try {
      final response = await _client.post('$_base/$retailerId/collection-preferences', data: req.toJson());
      return CollectionPreferences.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Credit Profile
  // ---------------------------------------------------------------------------

  Future<CreditProfile> getCreditProfile(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/credit-profile');
      return CreditProfile.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<CreditProfile> saveCreditProfile(String retailerId, CreditProfileRequest req) async {
    try {
      final response = await _client.post('$_base/$retailerId/credit-profile', data: req.toJson());
      return CreditProfile.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Outstanding
  // ---------------------------------------------------------------------------

  Future<OutstandingSummary> getOutstanding(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/outstanding');
      return OutstandingSummary.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Credit History
  // ---------------------------------------------------------------------------

  Future<List<CreditHistoryEntry>> getCreditHistory(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/credit-history');
      final data = response.data;
      if (data is List) {
        return data.map((e) => CreditHistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (data is Map && data['data'] is List) {
        return (data['data'] as List).map((e) => CreditHistoryEntry.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Operational Notes
  // ---------------------------------------------------------------------------

  Future<OperationalNote> getOperationalNotes(String retailerId) async {
    try {
      final response = await _client.get('$_base/$retailerId/operational-notes');
      return OperationalNote.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<OperationalNote> saveOperationalNotes(String retailerId, OperationalNoteRequest req) async {
    try {
      final response = await _client.put('$_base/$retailerId/operational-notes', data: req.toJson());
      return OperationalNote.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Business Categories
  // ---------------------------------------------------------------------------

  Future<List<BusinessCategory>> getBusinessCategories() async {
    try {
      final response = await _client.get('/api/v1/business-categories');
      final data = response.data;
      if (data is List) {
        return data.map((e) => BusinessCategory.fromJson(e as Map<String, dynamic>)).toList();
      }
      if (data is Map && data['data'] is List) {
        return (data['data'] as List).map((e) => BusinessCategory.fromJson(e as Map<String, dynamic>)).toList();
      }
      return [];
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BusinessCategory> createBusinessCategory(String name) async {
    try {
      final response = await _client.post('/api/v1/business-categories', data: {
        'name': name,
        'is_active': true,
      });
      return BusinessCategory.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BusinessCategory> getBusinessCategory(String id) async {
    try {
      final response = await _client.get('/api/v1/business-categories/$id');
      return BusinessCategory.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<BusinessCategory> updateBusinessCategory(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('/api/v1/business-categories/$id', data: data);
      return BusinessCategory.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteBusinessCategory(String id) async {
    try {
      await _client.delete('/api/v1/business-categories/$id');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Error Handling
  // ---------------------------------------------------------------------------

  ApiException _handleError(DioException e) {
    if (e.error is ApiException) return e.error as ApiException;
    if (e.type == DioExceptionType.connectionTimeout ||
        e.type == DioExceptionType.sendTimeout ||
        e.type == DioExceptionType.receiveTimeout) {
      return NetworkException();
    }
    if (e.type == DioExceptionType.connectionError) {
      return NetworkException();
    }
    if (e.response != null) {
      final statusCode = e.response!.statusCode;
      final message = _extractMessage(e.response!.data);
      switch (statusCode) {
        case 401:
          return AuthException(message);
        case 403:
          return PermissionDeniedException();
        case 404:
          return NotFoundException(message);
        case 409:
          return DuplicateException(message);
        case 422:
          return ValidationException(message);
        case 500:
          return ServerException(message);
        default:
          return ApiException(message: message, statusCode: statusCode);
      }
    }
    return ApiException(message: e.message ?? 'Unable to reach the server. Please check your connection and try again.');
  }

  String _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['detail'] != null) return data['detail'].toString();
      if (data['message'] != null) return data['message'].toString();
      if (data['error'] != null) return data['error'].toString();
    }
    return 'Unable to reach the server. Please check your connection and try again.';
  }
}
