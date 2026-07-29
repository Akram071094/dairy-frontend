import 'package:dio/dio.dart';
import 'package:dairy_frontend/core/network/api_client.dart';
import 'package:dairy_frontend/core/network/api_exceptions.dart';
import 'package:dairy_frontend/features/products/models/product_models.dart';

class ProductService {
  final ApiClient _client;
  ProductService({required ApiClient apiClient}) : _client = apiClient;

  static const _base = '/api/v1';

  Future<List<ProductFamily>> getProductFamilies({int? page, int? limit, String? search}) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      if (search != null) queryParameters['search'] = search;
      final response = await _client.get('$_base/product-families', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ProductFamily.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductFamily> getProductFamily(String id) async {
    try {
      final response = await _client.get('$_base/product-families/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return ProductFamily.fromJson(data['data'] as Map<String, dynamic>);
      }
      return ProductFamily.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductFamily> createProductFamily(ProductFamilyCreateRequest req) async {
    try {
      final response = await _client.post('$_base/product-families', data: req.toJson());
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return ProductFamily.fromJson(data['data'] as Map<String, dynamic>);
      }
      return ProductFamily.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductFamily> updateProductFamily(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/product-families/$id', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return ProductFamily.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return ProductFamily.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deleteProductFamily(String id) async {
    try {
      await _client.delete('$_base/product-families/$id');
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

  Future<void> restoreProductFamily(String id) async {
    try {
      await _client.post('$_base/product-families/$id/restore');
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

  Future<List<ProductFamily>> searchProductFamilies({
    required String q,
    String? categoryId,
    String? status,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{'q': q};
      if (categoryId != null) queryParameters['category_id'] = categoryId;
      if (status != null) queryParameters['status'] = status;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/product-families/search', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ProductFamily.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getProductFamilyWorkspace(String id) async {
    try {
      final response = await _client.get('$_base/product-families/$id/workspace');
      return response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : {};
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ProductSKU>> getProductSKUs({int? page, int? limit, String? search, String? familyId}) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      if (search != null) queryParameters['search'] = search;
      if (familyId != null) queryParameters['family_id'] = familyId;
      final response = await _client.get('$_base/product-skus', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ProductSKU.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> getProductSKU(String id) async {
    try {
      final response = await _client.get('$_base/product-skus/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return ProductSKU.fromJson(data['data'] as Map<String, dynamic>);
      }
      return ProductSKU.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> createProductSKU(ProductSKUCreateRequest req) async {
    try {
      final response = await _client.post('$_base/product-skus', data: req.toJson());
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return ProductSKU.fromJson(data['data'] as Map<String, dynamic>);
      }
      return ProductSKU.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductSKU> updateProductSKU(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/product-skus/$id', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return ProductSKU.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return ProductSKU.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archiveProductSKU(String id) async {
    try {
      await _client.post('$_base/product-skus/$id/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreProductSKU(String id) async {
    try {
      await _client.post('$_base/product-skus/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activateProductSKU(String id) async {
    try {
      await _client.post('$_base/product-skus/$id/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivateProductSKU(String id) async {
    try {
      await _client.post('$_base/product-skus/$id/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ProductSKU>> searchProductSKUs({
    required String q,
    String? familyId,
    String? status,
    String? measurementUnitId,
    String? packageTypeId,
    String? barcode,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{'q': q};
      if (familyId != null) queryParameters['family_id'] = familyId;
      if (status != null) queryParameters['status'] = status;
      if (measurementUnitId != null) queryParameters['measurement_unit_id'] = measurementUnitId;
      if (packageTypeId != null) queryParameters['package_type_id'] = packageTypeId;
      if (barcode != null) queryParameters['barcode'] = barcode;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/product-skus/search', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ProductSKU.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, dynamic>> getProductSKUWorkspace(String id) async {
    try {
      final response = await _client.get('$_base/product-skus/$id/workspace');
      return response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : {};
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<MeasurementUnit>> getMeasurementUnits({String? category, bool? isActive, int? page, int? limit}) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (category != null) queryParameters['category'] = category;
      if (isActive != null) queryParameters['is_active'] = isActive;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/measurement-units', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => MeasurementUnit.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<MeasurementUnit> getMeasurementUnit(String id) async {
    try {
      final response = await _client.get('$_base/measurement-units/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return MeasurementUnit.fromJson(data['data'] as Map<String, dynamic>);
      }
      return MeasurementUnit.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<MeasurementUnit> createMeasurementUnit(MeasurementUnitCreateRequest req) async {
    try {
      final response = await _client.post('$_base/measurement-units', data: req.toJson());
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return MeasurementUnit.fromJson(data['data'] as Map<String, dynamic>);
      }
      return MeasurementUnit.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<MeasurementUnit> updateMeasurementUnit(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/measurement-units/$id', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return MeasurementUnit.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return MeasurementUnit.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activateMeasurementUnit(String id) async {
    try {
      await _client.post('$_base/measurement-units/$id/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivateMeasurementUnit(String id) async {
    try {
      await _client.post('$_base/measurement-units/$id/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archiveMeasurementUnit(String id) async {
    try {
      await _client.post('$_base/measurement-units/$id/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreMeasurementUnit(String id) async {
    try {
      await _client.post('$_base/measurement-units/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<PackageType>> getPackageTypes({bool? isActive, int? page, int? limit}) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (isActive != null) queryParameters['is_active'] = isActive;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/package-types', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => PackageType.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PackageType> getPackageType(String id) async {
    try {
      final response = await _client.get('$_base/package-types/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return PackageType.fromJson(data['data'] as Map<String, dynamic>);
      }
      return PackageType.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PackageType> createPackageType(PackageTypeCreateRequest req) async {
    try {
      final response = await _client.post('$_base/package-types', data: req.toJson());
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return PackageType.fromJson(data['data'] as Map<String, dynamic>);
      }
      return PackageType.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<PackageType> updatePackageType(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/package-types/$id', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return PackageType.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return PackageType.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activatePackageType(String id) async {
    try {
      await _client.post('$_base/package-types/$id/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivatePackageType(String id) async {
    try {
      await _client.post('$_base/package-types/$id/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archivePackageType(String id) async {
    try {
      await _client.post('$_base/package-types/$id/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restorePackageType(String id) async {
    try {
      await _client.post('$_base/package-types/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ProductCategory>> getProductCategories() async {
    try {
      final response = await _client.get('$_base/product-categories');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ProductCategory.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductCategory> createProductCategory(ProductCategoryCreateRequest req) async {
    try {
      final response = await _client.post('$_base/product-categories', data: req.toJson());
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return ProductCategory.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return ProductCategory.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductCategory> getProductCategory(String id) async {
    try {
      final response = await _client.get('$_base/product-categories/$id');
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return ProductCategory.fromJson(data['data'] as Map<String, dynamic>);
      }
      return ProductCategory.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<ProductCategory> updateProductCategory(String id, Map<String, dynamic> data) async {
    try {
      final response = await _client.patch('$_base/product-categories/$id', data: data);
      final resData = response.data;
      if (resData is Map<String, dynamic> && resData.containsKey('data')) {
        return ProductCategory.fromJson(resData['data'] as Map<String, dynamic>);
      }
      return ProductCategory.fromJson(resData as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activateProductCategory(String id) async {
    try {
      await _client.post('$_base/product-categories/$id/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> deactivateProductCategory(String id) async {
    try {
      await _client.post('$_base/product-categories/$id/deactivate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> archiveProductCategory(String id) async {
    try {
      await _client.post('$_base/product-categories/$id/archive');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> restoreProductCategory(String id) async {
    try {
      await _client.post('$_base/product-categories/$id/restore');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<Pricing>> getPricing(String skuId) async {
    try {
      final response = await _client.get('$_base/product-skus/$skuId/pricing');
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => Pricing.fromJson(e as Map<String, dynamic>)).toList();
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

  Future<List<Pricing>> getPricingHistory(String skuId, {String? priceType, int? page, int? limit}) async {
    try {
      final queryParameters = <String, dynamic>{};
      if (priceType != null) queryParameters['price_type'] = priceType;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/product-skus/$skuId/pricing/history', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => Pricing.fromJson(e as Map<String, dynamic>)).toList();
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Pricing> schedulePricing(String skuId, PricingScheduleRequest req) async {
    try {
      final response = await _client.post('$_base/product-skus/$skuId/pricing/schedule', data: req.toJson());
      final data = response.data;
      if (data is Map<String, dynamic> && data.containsKey('data')) {
        return Pricing.fromJson(data['data'] as Map<String, dynamic>);
      }
      return Pricing.fromJson(data as Map<String, dynamic>);
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> activatePricing(String skuId, String pricingId) async {
    try {
      await _client.post('$_base/product-skus/$skuId/pricing/$pricingId/activate');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<void> expirePricing(String skuId, String pricingId) async {
    try {
      await _client.post('$_base/product-skus/$skuId/pricing/$pricingId/expire');
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<Map<String, List<dynamic>>> globalSearch({
    required String q,
    String? searchType,
    String? categoryId,
    String? status,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{'q': q};
      if (searchType != null) queryParameters['search_type'] = searchType;
      if (categoryId != null) queryParameters['category_id'] = categoryId;
      if (status != null) queryParameters['status'] = status;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/search', queryParameters: queryParameters);
      final data = response.data is Map<String, dynamic> ? response.data as Map<String, dynamic> : {};
      return data.map((key, value) => MapEntry(key, value is List ? value : []));
    } on DioException catch (e) {
      throw _handleError(e);
    }
  }

  Future<List<ProductSKU>> advancedSKUSearch({
    required String q,
    String? familyId,
    String? categoryId,
    String? status,
    String? measurementUnitId,
    String? packageTypeId,
    String? barcode,
    double? minPrice,
    double? maxPrice,
    int? page,
    int? limit,
  }) async {
    try {
      final queryParameters = <String, dynamic>{'q': q};
      if (familyId != null) queryParameters['family_id'] = familyId;
      if (categoryId != null) queryParameters['category_id'] = categoryId;
      if (status != null) queryParameters['status'] = status;
      if (measurementUnitId != null) queryParameters['measurement_unit_id'] = measurementUnitId;
      if (packageTypeId != null) queryParameters['package_type_id'] = packageTypeId;
      if (barcode != null) queryParameters['barcode'] = barcode;
      if (minPrice != null) queryParameters['min_price'] = minPrice;
      if (maxPrice != null) queryParameters['max_price'] = maxPrice;
      if (page != null) queryParameters['page'] = page;
      if (limit != null) queryParameters['limit'] = limit;
      final response = await _client.get('$_base/search/skus', queryParameters: queryParameters);
      final data = response.data;
      final list = (data is Map && data['data'] is List) ? data['data'] as List : data as List;
      return list.map((e) => ProductSKU.fromJson(e as Map<String, dynamic>)).toList();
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
