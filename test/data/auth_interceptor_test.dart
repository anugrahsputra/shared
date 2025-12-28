import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/shared.dart';

import '../mock.dart';

void main() {
  group('AuthInterceptor', () {
    late MockDio mockDio;
    late MockLocalStorageManager mockLocalStorageManager;
    late MockErrorInterceptorHandler mockErrorHandler;
    late AuthInterceptor authInterceptor;

    setUp(() {
      mockDio = MockDio();
      mockLocalStorageManager = MockLocalStorageManager();
      mockErrorHandler = MockErrorInterceptorHandler();

      GetIt.instance.reset();
      GetIt.instance.registerSingleton<Dio>(mockDio, instanceName: 'interceptor');
      GetIt.instance.registerSingleton<LocalStorageManager>(mockLocalStorageManager);

      authInterceptor = AuthInterceptor();
    });

    test('onError handles Unauthorized (401) by refreshing token and retrying', () async {
      final requestOptions = RequestOptions(path: '/original');
      final error = DioException(
        requestOptions: requestOptions,
        response: Response(
          requestOptions: requestOptions,
          statusCode: 401,
        ),
      );

      // Mock Token Refresh flow
      when(mockLocalStorageManager.readFromStorage('refresh_token'))
          .thenAnswer((_) async => 'old_refresh_token');
      
      final refreshResponse = Response(
        requestOptions: RequestOptions(path: '/auth/refresh'),
        statusCode: 200,
        data: {
          'access_token': 'new_access_token',
          'refresh_token': 'new_refresh_token',
        },
      );
      
      when(mockDio.post('/auth/refresh', data: anyNamed('data')))
          .thenAnswer((_) async => refreshResponse);
      
      when(mockLocalStorageManager.writeToStorage(any, any))
          .thenAnswer((_) async {});
          
      // Mock Retry Request
      final retryResponse = Response(
        requestOptions: requestOptions,
        statusCode: 200,
      );
      
      when(mockDio.request(
        any,
        data: anyNamed('data'),
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'),
      )).thenAnswer((_) async => retryResponse);

      await authInterceptor.onError(error, mockErrorHandler);

      // Verify token refresh
      verify(mockLocalStorageManager.readFromStorage('refresh_token')).called(1);
      verify(mockDio.post('/auth/refresh', data: {'refresh_token': 'old_refresh_token'})).called(1);
      verify(mockLocalStorageManager.writeToStorage('access_token', 'new_access_token')).called(1);
      
      // Verify retry
      verify(mockDio.request(
        '/original',
        data: anyNamed('data'),
        queryParameters: anyNamed('queryParameters'),
        options: anyNamed('options'), 
      )).called(1);
      
      verify(mockErrorHandler.resolve(any)).called(1);
    });

    test('onError handles Unauthorized (401) failure by clearing tokens and rejecting', () async {
      final error = DioException(
        requestOptions: RequestOptions(path: '/original'),
        response: Response(
          requestOptions: RequestOptions(path: '/original'),
          statusCode: 401,
        ),
      );

      when(mockLocalStorageManager.readFromStorage('refresh_token'))
          .thenAnswer((_) async => null); // No refresh token available

      await authInterceptor.onError(error, mockErrorHandler);

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
      verify(mockLocalStorageManager.deleteFromStorage('refresh_token')).called(1);

      final captured = verify(mockErrorHandler.reject(captureAny)).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError.error, isA<UnauthorizedException>());
      expect((rejectedError.error as UnauthorizedException).message, 'Session expired');
    });

    test('onError Unauthorized (401) handles null refresh token', () async {
      final req = RequestOptions(path: '/req');
      final err = DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenAnswer((_) async => null);

      await authInterceptor.onError(err, mockErrorHandler);

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
    });

    test('onError Unauthorized (401) handles refresh crash', () async {
      final req = RequestOptions(path: '/req');
      final err = DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenAnswer((_) async => 'some_token');
      // dio.post throws during refresh
      when(mockDio.post('/auth/refresh', data: anyNamed('data'))).thenThrow(DioException(requestOptions: RequestOptions()));

      await authInterceptor.onError(err, mockErrorHandler);

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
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
      final future1 = authInterceptor.onError(err1, mockErrorHandler);

      // 2. Trigger second 401 while refreshing
      final req2 = RequestOptions(path: '/req2');
      final err2 = DioException(requestOptions: req2, response: Response(requestOptions: req2, statusCode: 401));
      
      when(mockLocalStorageManager.readFromStorage('access_token')).thenAnswer((_) async => 'new_at');

      final future2 = authInterceptor.onError(err2, mockErrorHandler);

      await Future.wait([future1, future2]);

      verify(mockErrorHandler.resolve(retryResp)).called(2);
    });

    test('onError handles Unauthorized (401) refresh failure (exception)', () async {
      final req = RequestOptions(path: '/req');
      final err = DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenThrow(Exception('Refresh crash'));

      await authInterceptor.onError(err, mockErrorHandler);

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
      verify(mockErrorHandler.reject(any)).called(1);
    });
  });
}
