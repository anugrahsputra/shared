import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:shared/data/exceptions.dart';
import 'package:shared/data/interceptor_mixin.dart';
import 'package:shared/di.dart';
import 'package:shared/domain/local_storage_manager.dart';

class AuthInterceptor extends Interceptor with InterceptorMixin {
  final Logger log = Logger('AuthInterceptor');
  final Dio dio = di<Dio>(instanceName: 'interceptor');
  final LocalStorageManager localStoreManager = di<LocalStorageManager>();
  
  bool _isRefreshing = false;
  final List<Function> _retryQueue = [];

  Future<String?> _refreshToken() async {
    final refreshToken = await localStoreManager.readFromStorage(
      'refresh_token',
    );
    if (refreshToken == null) return null;

    try {
      final response = await dio.post(
        '/auth/refresh',
        data: {'refresh_token': refreshToken},
      );

      final newAccessToken = response.data['access_token'];
      final newRefreshToken = response.data['refresh_token'];

      await localStoreManager.writeToStorage(
        'access_token',
        newAccessToken.toString(),
      );
      await localStoreManager.writeToStorage(
        'refresh_token',
        newRefreshToken.toString(),
      );
      return newAccessToken.toString();
    } catch (e) {
      log.severe('Token refresh failed: $e');
      return null;
    }
  }

  Future<Response<T>> _retryRequest<T>(
    RequestOptions requestOptions, {
    String? newToken,
  }) async {
    final headers = Map<String, dynamic>.from(requestOptions.headers);

    if (newToken != null) {
      headers['Authorization'] = 'Bearer $newToken';
    }

    final options = Options(method: requestOptions.method, headers: headers);
    return dio.request(
      requestOptions.path,
      data: requestOptions.data,
      queryParameters: requestOptions.queryParameters,
      options: options,
    );
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (isUnauthorized(err)) {
      if (_isRefreshing) {
        _retryQueue.add(() async {
          final newToken = await localStoreManager.readFromStorage(
            'access_token',
          );
          final retryResponse = await _retryRequest(
            err.requestOptions,
            newToken: newToken,
          );
          handler.resolve(retryResponse);
        });
        return;
      }

      _isRefreshing = true;

      try {
        final newToken = await _refreshToken();

        if (newToken != null) {
          final queueResults = <Future<void>>[];
          for (final retry in _retryQueue) {
            queueResults.add(retry() as Future<void>);
          }

          await Future.wait(queueResults);
          _retryQueue.clear();

          final cloneReq = await _retryRequest(
            err.requestOptions,
            newToken: newToken,
          );
          _isRefreshing = false;
          return handler.resolve(cloneReq);
        } else {
          await localStoreManager.deleteFromStorage('access_token');
          await localStoreManager.deleteFromStorage('refresh_token');
          _isRefreshing = false;

          return handler.reject(
            DioException(
              requestOptions: err.requestOptions,
              error: UnauthorizedException(message: 'Session expired'),
            ),
          );
        }
      } catch (e) {
        _isRefreshing = false;
        await localStoreManager.deleteFromStorage('access_token');
        await localStoreManager.deleteFromStorage('refresh_token');

        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: UnauthorizedException(
              message: 'Authentication failed: ${e.toString()}',
            ),
          ),
        );
      }
    }
    super.onError(err, handler);
  }
}
