import 'dart:async';

import 'package:dio/dio.dart';
import 'package:shared/domain/network_info.dart';

class NetworkRequestRetrier {
  NetworkRequestRetrier({
    required this.dio,
    required this.networkInfo,
  });
  final Dio dio;
  final NetworkInfo networkInfo;

  Future<Response<T>> retryRequest<T>(RequestOptions requestOptions) {
    late StreamSubscription<bool> subscription;
    final completer = Completer<Response<T>>();

    subscription = networkInfo.onStatusChange.listen((isConnected) {
      if (isConnected) {
        subscription.cancel();

        completer.complete(
          dio.request(
            requestOptions.path,
            cancelToken: requestOptions.cancelToken,
            data: requestOptions.data,
            onReceiveProgress: requestOptions.onReceiveProgress,
            onSendProgress: requestOptions.onSendProgress,
            queryParameters: requestOptions.queryParameters,
            options: Options(
              persistentConnection: requestOptions.persistentConnection,
              contentType: requestOptions.contentType,
              extra: requestOptions.extra,
              followRedirects: requestOptions.followRedirects,
              headers: requestOptions.headers,
              listFormat: requestOptions.listFormat,
              maxRedirects: requestOptions.maxRedirects,
              method: requestOptions.method,
              receiveDataWhenStatusError:
                  requestOptions.receiveDataWhenStatusError,
              receiveTimeout: requestOptions.receiveTimeout,
              requestEncoder: requestOptions.requestEncoder,
              responseDecoder: requestOptions.responseDecoder,
              responseType: requestOptions.responseType,
              sendTimeout: requestOptions.sendTimeout,
              validateStatus: requestOptions.validateStatus,
            ),
          ),
        );
      }
    });

    return completer.future;
  }
}
