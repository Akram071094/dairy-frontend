import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/collections/models/collection_models.dart';

class CollectionService {
  final ApiClient _client;
  CollectionService({required ApiClient apiClient}) : _client = apiClient;

  static const _base = '/api/v1';

  Future<Collection> collectPayment(Map<String, dynamic> data) async {
    try {
      final response = await _client.post('$_base/collections/collect', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return Collection.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return Collection.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Collection> getCollection(String id) async {
    try {
      final response = await _client.get('$_base/collections/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Collection.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Collection.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Collection>> getCollections({
    String? retailerId,
    String? status,
    int page = 1,
    int perPage = 20,
  }) async {
    try {
      final queryParameters = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (retailerId != null) queryParameters['retailer_id'] = retailerId;
      if (status != null) queryParameters['status'] = status;
      final response = await _client.get('$_base/collections', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => Collection.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> verifyCollection(String id) async {
    try {
      await _client.post('$_base/collections/$id/verify');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> cancelCollection(String id, {String? reason}) async {
    try {
      await _client.post('$_base/collections/$id/cancel', data: {
        if (reason != null) 'reason': reason,
      });
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Outstanding> getOutstanding(String retailerId) async {
    try {
      final response = await _client.get('$_base/outstanding/$retailerId');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Outstanding.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Outstanding.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Outstanding>> getOutstandingSummary() async {
    try {
      final response = await _client.get('$_base/outstanding');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => Outstanding.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Credit> getCredit(String retailerId) async {
    try {
      final response = await _client.get('$_base/credit/$retailerId');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Credit.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Credit.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Credit>> getCreditSummary() async {
    try {
      final response = await _client.get('$_base/credit');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => Credit.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<CollectionException>> getExceptions({String? retailerId, String? status}) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (retailerId != null) queryParameters['retailer_id'] = retailerId;
      if (status != null) queryParameters['status'] = status;
      final response = await _client.get('$_base/exceptions', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => CollectionException.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> resolveException(String id, Map<String, dynamic> data) async {
    try {
      await _client.post('$_base/exceptions/$id/resolve', data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  ApiException _handleError(DioException e) {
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
    return ApiException(message: e.message ?? 'An unexpected error occurred');
  }

  String _extractMessage(dynamic data) {
    if (data is Map<String, dynamic>) {
      if (data['detail'] != null) return data['detail'].toString();
      if (data['message'] != null) return data['message'].toString();
      if (data['error'] != null) return data['error'].toString();
    }
    return 'An unexpected error occurred';
  }
}
