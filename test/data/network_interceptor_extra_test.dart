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
    late MockRequestInterceptorHandler mockRequestHandler;
    late MockResponseInterceptorHandler mockResponseHandler;
    late MockErrorInterceptorHandler mockErrorHandler;
    late NetworkInterceptor networkInterceptor;

    setUp(() {
      mockDio = MockDio();
      mockLocalStorageManager = MockLocalStorageManager();
      mockRequestRetrier = MockNetworkRequestRetrier();
      mockRequestHandler = MockRequestInterceptorHandler();
      mockResponseHandler = MockResponseInterceptorHandler();
      mockErrorHandler = MockErrorInterceptorHandler();

      GetIt.instance.reset();
      GetIt.instance.registerSingleton<Dio>(mockDio, instanceName: 'interceptor');
      GetIt.instance.registerSingleton<LocalStorageManager>(mockLocalStorageManager);

      networkInterceptor = NetworkInterceptor(requestRetrier: mockRequestRetrier);
    });

    test('onResponse handles 304 and String decoding', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 304,
        data: '{"key": "value"}',
      );
      networkInterceptor.onResponse(response, mockResponseHandler);
      verify(mockResponseHandler.next(response)).called(1);
    });

    test('onError handles Unauthorized (401) with retry queue', () async {
      // 1. Trigger first 401 - start refreshing
      final req1 = RequestOptions(path: '/req1');
      final err1 = DioException(requestOptions: req1, response: Response(requestOptions: req1, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenAnswer((_) async => 'ref_token');
      final refreshResponse = Response(
        requestOptions: RequestOptions(path: '/auth/refresh'),
        statusCode: 200,
        data: {'access_token': 'new_at', 'refresh_token': 'new_rt'},
      );
      when(mockDio.post('/auth/refresh', data: anyNamed('data'))).thenAnswer((_) async => refreshResponse);
      when(mockLocalStorageManager.writeToStorage(any, any)).thenAnswer((_) async {});
      
      // Mock retry response for all
      final retryResp = Response(requestOptions: RequestOptions(path: 'any'), statusCode: 200);
      when(mockDio.request(any, data: anyNamed('data'), queryParameters: anyNamed('queryParameters'), options: anyNamed('options')))
          .thenAnswer((_) async => retryResp);

      // Start first one (it will set _isRefreshing = true)
      final future1 = networkInterceptor.onError(err1, mockErrorHandler);

      // 2. Trigger second 401 while refreshing
      final req2 = RequestOptions(path: '/req2');
      final err2 = DioException(requestOptions: req2, response: Response(requestOptions: req2, statusCode: 401));
      
      when(mockLocalStorageManager.readFromStorage('access_token')).thenAnswer((_) async => 'new_at');

      final future2 = networkInterceptor.onError(err2, mockErrorHandler);

      await Future.wait([future1, future2]);

      verify(mockErrorHandler.resolve(retryResp)).called(2);
    });

    test('onError handles Unauthorized (401) refresh failure (exception)', () async {
      final req = RequestOptions(path: '/req');
      final err = DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenThrow(Exception('Refresh crash'));

      await networkInterceptor.onError(err, mockErrorHandler);

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
      verify(mockErrorHandler.reject(any)).called(1);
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
