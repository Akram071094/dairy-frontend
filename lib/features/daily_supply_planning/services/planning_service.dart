import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/daily_supply_planning/models/planning_models.dart';

class PlanningService {
  final ApiClient _client;
  PlanningService({required ApiClient apiClient}) : _client = apiClient;

  static const _planningBase = '/api/v1/planning';

  Future<PlanningBatch> generateDailyManifest(GeneratePlanningRequest request) async {
    try {
      final response = await _client.post(
        '$_planningBase/generate',
        data: request.toJson(),
      );
      return PlanningBatch.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> reviewDailyManifest(String id, {ReviewPlanningRequest? request}) async {
    try {
      await _client.post('$_planningBase/$id/review', data: request?.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> approveDailyManifest(String id, {ApprovePlanningRequest? request}) async {
    try {
      await _client.post('$_planningBase/$id/approve', data: request?.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> regenerateDailyManifest(String id, {RegeneratePlanningRequest? request}) async {
    try {
      await _client.post('$_planningBase/$id/regenerate', data: request?.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> cancelDailyPlanning(String id, {CancelPlanningRequest? request}) async {
    try {
      await _client.post('$_planningBase/$id/cancel', data: request?.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> modifyManifestItem(String manifestId, String itemId, {ModifyManifestItemRequest? request}) async {
    try {
      await _client.patch(
        '/api/v1/manifests/$manifestId/items/$itemId',
        data: request?.toJson(),
      );
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PlanningBatch> getPlanningBatch(String id) async {
    try {
      final response = await _client.get('$_planningBase/$id');
      return PlanningBatch.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<DeliveryManifest> getManifest(String id, {
    String? retailerId,
    String? supplyModel,
    String? deliverySession,
    String? status,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (retailerId != null && retailerId.isNotEmpty) params['retailer_id'] = retailerId;
      if (supplyModel != null && supplyModel.isNotEmpty) params['supply_model'] = supplyModel;
      if (deliverySession != null && deliverySession.isNotEmpty) params['delivery_session'] = deliverySession;
      if (status != null && status.isNotEmpty) params['status'] = status;
      final response = await _client.get(
        '$_planningBase/$id/manifest',
        queryParameters: params.isNotEmpty ? params : null,
      );
      return DeliveryManifest.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PlanningSummary> getPlanningSummary(String id) async {
    try {
      final response = await _client.get('$_planningBase/$id/summary');
      return PlanningSummary.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<PlanningException>> getPlanningExceptions(String id, {
    String? exceptionType,
    String? severity,
    String? status,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (exceptionType != null && exceptionType.isNotEmpty) params['exception_type'] = exceptionType;
      if (severity != null && severity.isNotEmpty) params['severity'] = severity;
      if (status != null && status.isNotEmpty) params['status'] = status;
      final response = await _client.get(
        '$_planningBase/$id/exceptions',
        queryParameters: params.isNotEmpty ? params : null,
      );
      return _unwrapList(response.data)
          .map((e) => PlanningException.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PlanningException> resolveException(String id, ResolveExceptionRequest request) async {
    try {
      final response = await _client.post(
        '/api/v1/exceptions/$id/resolve',
        data: request.toJson(),
      );
      return PlanningException.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<PlanningBatch>> listPlanningBatches({
    DateTime? planningDate,
    String? planningSession,
    String? status,
    int? page,
    int? perPage,
    String? sortBy,
    String? sortOrder,
  }) async {
    try {
      final params = <String, dynamic>{};
      if (planningDate != null) {
        final d = planningDate;
        params['planning_date'] =
            '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      }
      if (planningSession != null && planningSession.isNotEmpty) {
        params['planning_session'] = planningSession;
      }
      if (status != null && status.isNotEmpty) params['status'] = status;
      if (page != null) params['page'] = page;
      if (perPage != null) params['per_page'] = perPage;
      if (sortBy != null && sortBy.isNotEmpty) params['sort_by'] = sortBy;
      if (sortOrder != null && sortOrder.isNotEmpty) params['sort_order'] = sortOrder;

      final response = await _client.get(
        _planningBase,
        queryParameters: params.isNotEmpty ? params : null,
      );
      return _unwrapList(response.data)
          .map((e) => PlanningBatch.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Map<String, dynamic> _unwrap(dynamic data) {
    if (data is Map && data['data'] is Map<String, dynamic>) {
      return data['data'] as Map<String, dynamic>;
    }
    return (data is Map<String, dynamic>) ? data : <String, dynamic>{};
  }

  List<dynamic> _unwrapList(dynamic data) {
    if (data is List) return data;
    if (data is Map && data['data'] is List) return data['data'] as List;
    return const [];
  }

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
