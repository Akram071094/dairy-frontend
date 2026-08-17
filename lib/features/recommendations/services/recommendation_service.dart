import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/recommendations/models/recommendation_models.dart';

class RecommendationService {
  final ApiClient _client;
  RecommendationService({required ApiClient apiClient}) : _client = apiClient;

  static const _base = '/api/v1/recommendations';

  Future<List<RecommendationDomainInfo>> listDomains() async {
    try {
      final response = await _client.get(_base);
      final data = response.data;
      final list = (data is List) ? data : (data is Map && data['data'] is List ? data['data'] as List : [data]);
      return list
          .map((e) => RecommendationDomainInfo.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RecommendationResponse> generateRecommendations({
    required String organizationId,
    String domain = 'stock',
    int topN = 10,
  }) async {
    try {
      final response = await _client.post(
        _base,
        data: {
          'organization_id': organizationId,
          'domain': domain,
          'top_n': topN,
        },
      );
      return RecommendationResponse.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<RecommendationResponse> getStoredRecommendations({
    required String organizationId,
    String domain = 'stock',
  }) async {
    try {
      final response = await _client.get(
        '$_base/stored/$organizationId',
        queryParameters: {'domain': domain},
      );
      return RecommendationResponse.fromJson(response.data as Map<String, dynamic>);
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