import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/shared.dart';

import '../mock.dart';

void main() {
  group('NetworkInterceptor Formatting & Refresh', () {
    late MockDio mockDio;
    late MockLocalStorageManager mockLocalStorageManager;
    late MockNetworkRequestRetrier mockRequestRetrier;
    late MockRequestInterceptorHandler mockRequestHandler;
    late NetworkInterceptor networkInterceptor;

    setUp(() {
      mockDio = MockDio();
      mockLocalStorageManager = MockLocalStorageManager();
      mockRequestRetrier = MockNetworkRequestRetrier();
      mockRequestHandler = MockRequestInterceptorHandler();

      GetIt.instance.reset();
      GetIt.instance.registerSingleton<Dio>(mockDio, instanceName: 'interceptor');
      GetIt.instance.registerSingleton<LocalStorageManager>(mockLocalStorageManager);

      networkInterceptor = NetworkInterceptor(requestRetrier: mockRequestRetrier);
    });

    test('onRequest logs FormData correctly', () {
      final formData = FormData.fromMap({
        'field1': 'value1',
        'file1': MultipartFile.fromString('content', filename: 'test.txt'),
      });
      final options = RequestOptions(path: '/test', method: 'POST', data: formData);
      
      networkInterceptor.onRequest(options, mockRequestHandler);
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onRequest logs List data correctly', () {
      final options = RequestOptions(path: '/test', method: 'POST', data: ['a', 'b']);
      networkInterceptor.onRequest(options, mockRequestHandler);
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onRequest handles data that cannot be formatted', () {
      final options = RequestOptions(path: '/test', method: 'POST', data: 123);
      networkInterceptor.onRequest(options, mockRequestHandler);
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onError Unauthorized (401) handles null refresh token', () async {
      final req = RequestOptions(path: '/req');
      final err = DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenAnswer((_) async => null);

      await networkInterceptor.onError(err, MockErrorInterceptorHandler());

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
    });

    test('onError Unauthorized (401) handles refresh crash', () async {
      final req = RequestOptions(path: '/req');
      final err = DioException(requestOptions: req, response: Response(requestOptions: req, statusCode: 401));

      when(mockLocalStorageManager.readFromStorage('refresh_token')).thenAnswer((_) async => 'some_token');
      // dio.post throws during refresh
      when(mockDio.post('/auth/refresh', data: anyNamed('data'))).thenThrow(DioException(requestOptions: RequestOptions()));

      await networkInterceptor.onError(err, MockErrorInterceptorHandler());

      verify(mockLocalStorageManager.deleteFromStorage('access_token')).called(1);
    });
  });
}