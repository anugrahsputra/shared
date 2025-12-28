import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/shared.dart';

import '../mock.dart';

void main() {
  group('NetworkInterceptor Extra Coverage', () {
    late MockDio mockDio;
    late MockLocalStorageManager mockLocalStorageManager;
    late MockNetworkRequestRetrier mockRequestRetrier;
    late MockErrorInterceptorHandler mockErrorHandler;
    late NetworkInterceptor networkInterceptor;

    setUp(() {
      mockDio = MockDio();
      mockLocalStorageManager = MockLocalStorageManager();
      mockRequestRetrier = MockNetworkRequestRetrier();
      mockErrorHandler = MockErrorInterceptorHandler();

      GetIt.instance.reset();
      GetIt.instance.registerSingleton<Dio>(mockDio, instanceName: 'interceptor');
      GetIt.instance.registerSingleton<LocalStorageManager>(mockLocalStorageManager);

      networkInterceptor = NetworkInterceptor(requestRetrier: mockRequestRetrier);
    });

    test('onError handles Connection Error retry failure', () async {
      final error = DioException(requestOptions: RequestOptions(path: '/test'), type: DioExceptionType.connectionError);
      when(mockRequestRetrier.retryRequest(any)).thenThrow(NetworkException());

      await networkInterceptor.onError(error, mockErrorHandler);

      final captured = verify(mockErrorHandler.reject(captureAny)).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError.error, isA<NetworkException>());
    });

    test('onError handles Unknown Error', () async {
      final error = DioException(requestOptions: RequestOptions(path: '/test'));
      // InterceptorMixin logic makes it Unknown if type is other and error is null
      
      await networkInterceptor.onError(error, mockErrorHandler);
      
      final captured = verify(mockErrorHandler.reject(captureAny)).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError.error, isA<UnknownException>());
    });
  });
}
