import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/execution/models/execution_models.dart';

class ExecutionService {
  final ApiClient _client;
  ExecutionService({required ApiClient apiClient}) : _client = apiClient;

  static const _base = '/api/v1/execution';

  Future<Execution> startExecution(String manifestId, {String? deliverySession}) async {
    try {
      final response = await _client.post('$_base/start', data: {
        'manifest_id': manifestId,
        if (deliverySession != null) 'delivery_session': deliverySession,
      });
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Execution.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Execution.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Execution> completeExecution(String executionId) async {
    try {
      final response = await _client.post('$_base/$executionId/complete');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Execution.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Execution.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getMyExecution() async {
    try {
      final response = await _client.get('$_base/my');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return data['data'] as Map<String, dynamic>;
      }
      return data as Map<String, dynamic>;
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Execution> getExecution(String executionId) async {
    try {
      final response = await _client.get('$_base/$executionId');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Execution.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Execution.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ExecutionSummary> getExecutionSummary(String executionId) async {
    try {
      final response = await _client.get('$_base/$executionId/summary');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return ExecutionSummary.fromJson(data['data'] as Map<String, dynamic>);
      }
      return ExecutionSummary.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ExecutionVisit>> getVisits(String executionId, {String? status, int page = 1, int perPage = 20}) async {
    try {
      final queryParameters = <String, dynamic>{'page': page, 'per_page': perPage};
      if (status != null) queryParameters['status'] = status;
      final response = await _client.get('$_base/$executionId/visits', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ExecutionVisit.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> startVisit(String executionId, String visitId) async {
    try {
      await _client.post('$_base/$executionId/visits/$visitId/start');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> completeVisit(String executionId, String visitId) async {
    try {
      await _client.post('$_base/$executionId/visits/$visitId/complete');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> skipVisit(String executionId, String visitId, {String? reason}) async {
    try {
      await _client.post('$_base/$executionId/visits/$visitId/skip', data: {
        if (reason != null) 'reason': reason,
      });
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> recordDeliveredItems(String executionId, String visitId, Map<String, dynamic> data) async {
    try {
      await _client.post('$_base/$executionId/visits/$visitId/items', data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> recordReturns(String executionId, String visitId, Map<String, dynamic> data) async {
    try {
      await _client.post('$_base/$executionId/visits/$visitId/returns', data: data);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> recordException(String executionId, String visitId, Map<String, dynamic> data) async {
    try {
      await _client.post('$_base/$executionId/visits/$visitId/exceptions', data: data);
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
