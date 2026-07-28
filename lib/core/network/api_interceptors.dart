import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_constants.dart';
import 'api_exceptions.dart';

class AuthInterceptor extends Interceptor {
  final FlutterSecureStorage _storage;
  // Separate Dio instance used only for the refresh call (avoids infinite loop)
  Dio? _refreshDio;
  bool _isRefreshing = false;
  final List<({RequestOptions options, ErrorInterceptorHandler handler})> _pendingQueue = [];

  AuthInterceptor(this._storage);

  void _initRefreshDio(String baseUrl) {
    _refreshDio ??= Dio(BaseOptions(baseUrl: baseUrl, connectTimeout: const Duration(seconds: 10)));
  }

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _storage.read(key: AppConstants.accessTokenKey);
    if (token != null) {
      options.headers['Authorization'] = 'Bearer $token';
    }
    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401) {
      handler.next(err);
      return;
    }

    // Skip refresh for the refresh endpoint itself to avoid loops
    if (err.requestOptions.path.contains('/auth/refresh')) {
      await _clearCredentials();
      handler.next(err);
      return;
    }

    if (_isRefreshing) {
      _pendingQueue.add((options: err.requestOptions, handler: handler));
      return;
    }

    _isRefreshing = true;
    _initRefreshDio(err.requestOptions.baseUrl);

    try {
      final refreshToken = await _storage.read(key: AppConstants.refreshTokenKey);
      if (refreshToken == null) {
        await _clearCredentials();
        handler.next(err);
        return;
      }

      final res = await _refreshDio!.post(
        '/api/v1/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newAccessToken = res.data['access_token'] as String?;
      final newRefreshToken = res.data['refresh_token'] as String?;
      if (newAccessToken == null) throw Exception('No access token in refresh response');

      await _storage.write(key: AppConstants.accessTokenKey, value: newAccessToken);
      if (newRefreshToken != null) {
        await _storage.write(key: AppConstants.refreshTokenKey, value: newRefreshToken);
      }

      // Retry original request with new token
      final retryOpts = err.requestOptions;
      retryOpts.headers['Authorization'] = 'Bearer $newAccessToken';
      final retryDio = Dio(BaseOptions(baseUrl: retryOpts.baseUrl));
      final retryRes = await retryDio.fetch(retryOpts);
      handler.resolve(retryRes);

      // Flush pending queue
      for (final pending in _pendingQueue) {
        pending.options.headers['Authorization'] = 'Bearer $newAccessToken';
        final pDio = Dio(BaseOptions(baseUrl: pending.options.baseUrl));
        try {
          final pRes = await pDio.fetch(pending.options);
          pending.handler.resolve(pRes);
        } catch (e) {
          pending.handler.next(err);
        }
      }
    } catch (_) {
      await _clearCredentials();
      handler.next(err);
      for (final pending in _pendingQueue) {
        pending.handler.next(err);
      }
    } finally {
      _pendingQueue.clear();
      _isRefreshing = false;
    }
  }

  Future<void> _clearCredentials() async {
    await _storage.delete(key: AppConstants.accessTokenKey);
    await _storage.delete(key: AppConstants.refreshTokenKey);
  }
}

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    if (err.type == DioExceptionType.connectionTimeout ||
        err.type == DioExceptionType.receiveTimeout) {
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: NetworkException('Connection timed out. Check your internet or if the backend is awake.'),
          type: err.type,
        ),
      );
      return;
    }

    if (err.type == DioExceptionType.connectionError) {
      handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: NetworkException(
            'Cannot reach the server (${err.message ?? 'connection failed'}). '
            'Verify the phone has internet and can reach the backend URL.',
          ),
          type: err.type,
        ),
      );
      return;
    }

    final response = err.response;
    if (response != null) {
      final data = response.data;
      final message = data?['message'] ?? data?['detail'] ?? 'Something went wrong';

      debugPrint('[ERROR_INTERCEPTOR] status=${response.statusCode} message=$message');

      switch (response.statusCode) {
        case 401:
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: AuthException(message),
              response: response,
              type: err.type,
            ),
          );
          return;
        case 403:
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: PermissionDeniedException(message),
              response: response,
              type: err.type,
            ),
          );
          return;
        case 404:
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: NotFoundException(message),
              response: response,
              type: err.type,
            ),
          );
          return;
        case 409:
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: DuplicateException(message),
              response: response,
              type: err.type,
            ),
          );
          return;
        case 422:
          final fieldErrors = _parseFieldErrors(data);
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: ValidationException(message, fieldErrors: fieldErrors),
              response: response,
              type: err.type,
            ),
          );
          return;
        default:
          handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: ServerException(message),
              response: response,
              type: err.type,
            ),
          );
          return;
      }
    } else {
      debugPrint('[ERROR_INTERCEPTOR] no response, type=${err.type} message=${err.message}');
    }
    handler.next(err);
  }

  Map<String, String?>? _parseFieldErrors(dynamic data) {
    if (data is Map && data.containsKey('detail')) {
      final detail = data['detail'];
      if (detail is List) {
        final errors = <String, String?>{};
        for (final d in detail) {
          if (d is Map) {
            final loc = d['loc'];
            final field = loc is List && loc.length > 1 ? loc.last.toString() : null;
            if (field != null) {
              errors[field] = d['msg'];
            }
          }
        }
        return errors;
      }
    }
    return null;
  }
}

class ResponseEnvelopeInterceptor extends Interceptor {
  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    if (response.data is Map<String, dynamic>) {
      final body = response.data as Map<String, dynamic>;
      if (body.containsKey('success') && body.containsKey('data')) {
        response.data = body['data'];
      }
    }
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final response = err.response;
    if (response?.data is Map<String, dynamic>) {
      final body = response!.data as Map<String, dynamic>;
      if (body.containsKey('error')) {
        final error = body['error'] as Map<String, dynamic>?;
        if (error != null) {
          response.data = {
            'message': error['message'] ?? 'Something went wrong',
            'error_code': error['code'],
            'details': error['details'] ?? [],
          };
        }
      } else if (body.containsKey('detail')) {
        response.data = {
          'message': body['detail'].toString(),
          'error_code': null,
          'details': [],
        };
      }
    }
    handler.next(err);
  }
}

class LoggingInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final method = options.method;
    final uri = options.uri;
    final data = options.data is Map ? (options.data as Map) : null;
    debugPrint('[HTTP -->] $method $uri');
    if (data != null) {
      final filtered = Map<String, dynamic>.from(data);
      if (filtered.containsKey('password')) filtered['password'] = '***';
      if (filtered.containsKey('current_password')) filtered['current_password'] = '***';
      if (filtered.containsKey('new_password')) filtered['new_password'] = '***';
      debugPrint('[HTTP -->] Body: $filtered');
    }
    handler.next(options);
  }

  @override
  void onResponse(Response response, ResponseInterceptorHandler handler) {
    final uri = response.requestOptions.uri;
    debugPrint('[HTTP <--] ${response.statusCode} $uri');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    final uri = err.requestOptions.uri;
    final statusCode = err.response?.statusCode;
    final data = err.response?.data;
    debugPrint('[HTTP ERROR] $statusCode $uri');
    if (data != null) debugPrint('[HTTP ERROR] Response data: $data');
    debugPrint('[HTTP ERROR] ${err.error}');
    handler.next(err);
  }
}
