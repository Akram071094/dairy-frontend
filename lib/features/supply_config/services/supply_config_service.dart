import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/supply_config/models/supply_config_models.dart';

class SupplyConfigService {
  final ApiClient _client;
  SupplyConfigService({required ApiClient apiClient}) : _client = apiClient;

  static const _retailersBase = '/api/v1/retailers';

  // ---------------------------------------------------------------------------
  // Supply Configuration
  // ---------------------------------------------------------------------------

  Future<SupplyConfiguration> getSupplyConfiguration(String retailerId) async {
    try {
      final response = await _client.get('$_retailersBase/$retailerId/supply-configuration');
      return SupplyConfiguration.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<SupplyConfiguration> createSupplyConfiguration(
      String retailerId, SupplyConfigurationCreateRequest req) async {
    try {
      final response =
          await _client.post('$_retailersBase/$retailerId/supply-configuration', data: req.toJson());
      return SupplyConfiguration.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<SupplyConfiguration> updateSupplyConfiguration(
      String retailerId, Map<String, dynamic> data) async {
    try {
      final response =
          await _client.patch('$_retailersBase/$retailerId/supply-configuration', data: data);
      return SupplyConfiguration.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Standing Orders
  // ---------------------------------------------------------------------------

  Future<List<StandingOrder>> listStandingOrders(
    String retailerId, {
    String? status,
    String? deliverySession,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (status != null && status.isNotEmpty) params['status'] = status;
      if (deliverySession != null && deliverySession.isNotEmpty) {
        params['delivery_session'] = deliverySession;
      }
      final response = await _client.get('$_retailersBase/$retailerId/standing-orders',
          queryParameters: params);
      return _unwrapList(response.data)
          .map((e) => StandingOrder.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StandingOrder> createStandingOrder(
      String retailerId, StandingOrderCreateRequest req) async {
    try {
      final response =
          await _client.post('$_retailersBase/$retailerId/standing-orders', data: req.toJson());
      return StandingOrder.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StandingOrder> updateStandingOrder(String orderId, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('/api/v1/standing-orders/$orderId', data: data);
      return StandingOrder.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteStandingOrder(String orderId) async {
    try {
      await _client.delete('/api/v1/standing-orders/$orderId');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StandingOrderLifecycle> suspendStandingOrder(String orderId, String reason) async {
    try {
      final response = await _client.post('/api/v1/standing-orders/$orderId/suspend',
          data: OrderActionRequest(reason: reason).toJson());
      return StandingOrderLifecycle.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<StandingOrderLifecycle> resumeStandingOrder(String orderId) async {
    try {
      final response = await _client.post('/api/v1/standing-orders/$orderId/resume');
      return StandingOrderLifecycle.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Daily Orders
  // ---------------------------------------------------------------------------

  Future<List<DailyOrder>> listDailyOrders(
    String retailerId, {
    String? status,
    DateTime? orderDate,
    String? source,
    int page = 1,
    int perPage = 50,
  }) async {
    try {
      final params = <String, dynamic>{
        'page': page,
        'per_page': perPage,
      };
      if (status != null && status.isNotEmpty) params['status'] = status;
      if (orderDate != null) {
        final d = orderDate;
        params['order_date'] =
            '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
      }
      if (source != null && source.isNotEmpty) params['source'] = source;
      final response = await _client.get('$_retailersBase/$retailerId/daily-orders',
          queryParameters: params);
      return _unwrapList(response.data)
          .map((e) => DailyOrder.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<DailyOrder> createDailyOrder(String retailerId, DailyOrderCreateRequest req) async {
    try {
      final response =
          await _client.post('$_retailersBase/$retailerId/daily-orders', data: req.toJson());
      return DailyOrder.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<DailyOrderLifecycle> confirmDailyOrder(String orderId) async {
    try {
      final response = await _client.post('/api/v1/daily-orders/$orderId/confirm');
      return DailyOrderLifecycle.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<DailyOrderLifecycle> cancelDailyOrder(String orderId, String reason) async {
    try {
      final response = await _client.post('/api/v1/daily-orders/$orderId/cancel',
          data: OrderActionRequest(reason: reason).toJson());
      return DailyOrderLifecycle.fromJson(_unwrap(response.data));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Supply History
  // ---------------------------------------------------------------------------

  Future<List<SupplyHistory>> listSupplyHistory(String retailerId, {String? changeType}) async {
    try {
      final params = <String, dynamic>{};
      if (changeType != null && changeType.isNotEmpty) params['change_type'] = changeType;
      final response = await _client.get('$_retailersBase/$retailerId/supply-history',
          queryParameters: params.isNotEmpty ? params : null);
      return _unwrapList(response.data)
          .map((e) => SupplyHistory.fromJson(e as Map<String, dynamic>))
          .toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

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
