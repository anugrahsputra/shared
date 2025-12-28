import 'package:dio/dio.dart';
import 'package:logging/logging.dart';
import 'package:shared/di.dart';
import 'package:shared/shared.dart';

class NetworkInterceptor extends Interceptor with InterceptorMixin {
  NetworkInterceptor({NetworkRequestRetrier? requestRetrier})
    : requestRetrier =
          requestRetrier ??
          NetworkRequestRetrier(
            dio: di<Dio>(instanceName: 'interceptor'),
            networkInfo: di<NetworkInfo>(),
          );

  final Logger log = Logger('NetworkInterceptor');
  final Dio dio = di<Dio>(instanceName: 'interceptor');
  final LocalStorageManager localStoreManager = di<LocalStorageManager>();
  final NetworkRequestRetrier requestRetrier;

  Duration _getRetryDelay(DioException err) {
    final retryAfter = err.response?.headers.value('Retry-After');

    if (retryAfter == null) {
      return const Duration(seconds: 2); // fallback
    }

    final seconds = int.tryParse(retryAfter);
    if (seconds != null) {
      return Duration(seconds: seconds);
    }

    final retryDate = DateTime.tryParse(retryAfter);
    if (retryDate != null) {
      final diff = retryDate.difference(DateTime.now());
      return diff.isNegative ? Duration.zero : diff;
    }

    return const Duration(seconds: 2);
  }

  int _getRetryCount(RequestOptions options) {
    return options.extra['retry_count'] ?? 0;
  }

  void _incrementRetry(RequestOptions options) {
    options.extra['retry_count'] = _getRetryCount(options) + 1;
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
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['Content-Type'] = 'application/json';
    options.headers['x-api-key'] = 'reqres-free-v1';
    super.onRequest(options, handler);
  }

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    if (isBadRequest(err)) {
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: BadRequestException(
            message: err.response!.data['error'] as String,
          ),
        ),
      );
    } else if (isForbidden(err)) {
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: ForbiddenException(),
        ),
      );
    } else if (isNotFound(err)) {
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: NotFoundException(),
        ),
      );
    } else if (isTooManyRequest(err)) {
      final retries = _getRetryCount(err.requestOptions);

      if (retries >= 3) {
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: TooManyRequestException(
              message: 'Rate limit exceeded. Try again later.',
            ),
          ),
        );
      }

      final delay = _getRetryDelay(err);
      log.warning('429 received. Retrying in ${delay.inSeconds}s');

      _incrementRetry(err.requestOptions);

      await Future.delayed(delay);

      final response = await _retryRequest(
        err.requestOptions,
        newToken: await localStoreManager.readFromStorage('access_token'),
      );

      return handler.resolve(response);
    } else if (isConnectionError(err)) {
      try {
        log.warning('Connection Error: ${err.requestOptions.uri}');
        final response = await requestRetrier.retryRequest(err.requestOptions);
        return handler.resolve(response);
      } on NetworkException {
        log.severe('Connection Error: ${err.requestOptions.uri}');
        return handler.reject(
          DioException(
            requestOptions: err.requestOptions,
            error: NetworkException(),
          ),
        );
      }
    } else if (isUnauthorized(err)) {
      super.onError(err, handler);
    } else {
      // Check if it's already a custom exception
      if (err.error is Failure) {
        return super.onError(err, handler);
      }
      return handler.reject(
        DioException(
          requestOptions: err.requestOptions,
          error: UnknownException(),
        ),
      );
    }
  }
}
