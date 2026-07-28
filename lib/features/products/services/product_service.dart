import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class ProductService {
  final ApiClient _client;
  ProductService({required ApiClient apiClient}) : _client = apiClient;

  static const _base = '/api/v1';

  // ── Product Families ──────────────────────────────────────────────────────

  Future<List<ProductFamily>> getProductFamilies({
    int? page,
    int? limit,
    String? search,
  }) async {
    try {
      final q = <String, dynamic>{};
      if (page != null) q['page'] = page;
      if (limit != null) q['limit'] = limit;
      if (search != null && search.isNotEmpty) q['search'] = search;
      final response = await _client.get('$_base/product-families',
          queryParameters: q.isNotEmpty ? q : null);
      final data = response.data;
      final list = data is List ? data : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List).map((e) => ProductFamily.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductFamily> getProductFamily(String id) async {
    try {
      final response = await _client.get('$_base/product-families/$id');
      return ProductFamily.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductFamily> createProductFamily(ProductFamilyCreateRequest req) async {
    try {
      final response = await _client.post('$_base/product-families', data: req.toJson());
      return ProductFamily.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductFamily> updateProductFamily(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/product-families/$id', data: data);
      return ProductFamily.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archiveProductFamily(String id) async {
    try {
      await _client.post('$_base/product-families/$id/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activateProductFamily(String id) async {
    try {
      await _client.post('$_base/product-families/$id/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Product SKUs ──────────────────────────────────────────────────────────

  Future<List<ProductSKU>> getProductSKUs({
    int? page,
    int? limit,
    String? search,
    String? familyId,
  }) async {
    try {
      final q = <String, dynamic>{};
      if (page != null) q['page'] = page;
      if (limit != null) q['limit'] = limit;
      if (search != null && search.isNotEmpty) q['search'] = search;
      if (familyId != null) q['family_id'] = familyId;
      final response = await _client.get('$_base/product-skus',
          queryParameters: q.isNotEmpty ? q : null);
      final data = response.data;
      final list = data is List ? data : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List).map((e) => ProductSKU.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> getProductSKU(String id) async {
    try {
      final response = await _client.get('$_base/product-skus/$id');
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> createProductSKU(ProductSKUCreateRequest req) async {
    try {
      final response = await _client.post('$_base/product-skus', data: req.toJson());
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> updateProductSKU(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/product-skus/$id', data: data);
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> archiveProductSKU(String id) async {
    try {
      final response = await _client.post('$_base/product-skus/$id/archive');
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> activateProductSKU(String id) async {
    try {
      final response = await _client.post('$_base/product-skus/$id/activate');
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivateProductFamily(String id) async {
    try {
      await _client.post('$_base/product-families/$id/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreProductFamily(String id) async {
    try {
      await _client.post('$_base/product-families/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> deactivateProductSKU(String id) async {
    try {
      final response = await _client.post('$_base/product-skus/$id/deactivate');
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> restoreProductSKU(String id) async {
    try {
      final response = await _client.post('$_base/product-skus/$id/restore');
      return ProductSKU.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Reference Data ────────────────────────────────────────────────────────

  Future<List<MeasurementUnit>> getMeasurementUnits() async {
    try {
      final response = await _client.get('$_base/measurement-units');
      final data = response.data;
      final list = data is List ? data : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List).map((e) => MeasurementUnit.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<MeasurementUnit> createMeasurementUnit(MeasurementUnitCreateRequest req) async {
    try {
      final response = await _client.post('$_base/measurement-units', data: req.toJson());
      return MeasurementUnit.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<PackageType>> getPackageTypes() async {
    try {
      final response = await _client.get('$_base/package-types');
      final data = response.data;
      final list = data is List ? data : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List).map((e) => PackageType.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PackageType> createPackageType(PackageTypeCreateRequest req) async {
    try {
      final response = await _client.post('$_base/package-types', data: req.toJson());
      return PackageType.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ProductCategory>> getProductCategories() async {
    try {
      final response = await _client.get('$_base/product-categories');
      final data = response.data;
      final list = data is List ? data : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List).map((e) => ProductCategory.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductCategory> createProductCategory(ProductCategoryCreateRequest req) async {
    try {
      final response = await _client.post('$_base/product-categories', data: req.toJson());
      return ProductCategory.fromJson(response.data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Pricing ───────────────────────────────────────────────────────────────

  Future<List<Pricing>> getPricing(String skuId) async {
    try {
      final response = await _client.get('$_base/product-skus/$skuId/pricing');
      final data = response.data;
      final list = data is List ? data : (data is Map ? (data['data'] ?? data['items'] ?? []) : []);
      return (list as List).map((e) => Pricing.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> updatePricing(String skuId, PricingUpdateRequest req) async {
    try {
      await _client.patch('$_base/product-skus/$skuId/pricing', data: req.toJson());
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  // ── Error handling ────────────────────────────────────────────────────────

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
