import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/shared.dart';

import '../mock.dart';

class TestInterceptor extends Interceptor with InterceptorMixin {}

void main() {
  group('InterceptorMixin', () {
    late TestInterceptor interceptor;

    setUp(() {
      interceptor = TestInterceptor();
    });

    test('isBadRequest should return true for status code 400', () {
      final error = DioException(
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 400),
      );
      expect(interceptor.isBadRequest(error), isTrue);
    });

    test('isUnauthorized should return true for status code 401', () {
      final error = DioException(
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 401),
      );
      expect(interceptor.isUnauthorized(error), isTrue);
    });

    test('isForbidden should return true for status code 403', () {
      final error = DioException(
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 403),
      );
      expect(interceptor.isForbidden(error), isTrue);
    });

    test('isNotFound should return true for status code 404', () {
      final error = DioException(
        requestOptions: RequestOptions(),
        response: Response(requestOptions: RequestOptions(), statusCode: 404),
      );
      expect(interceptor.isNotFound(error), isTrue);
    });

    test('isConnectionError should return true for connection error', () {
      final error = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.connectionError,
      );
      expect(interceptor.isConnectionError(error), isTrue);
    });

    test('isUnknownError should return true for unknown error', () {
      final error = DioException(requestOptions: RequestOptions());
      expect(interceptor.isUnknownError(error), isTrue);
    });
  });

  group('NetworkRequestRetrier', () {
    late MockDio mockDio;
    late MockNetworkInfo mockNetworkInfo;
    late NetworkRequestRetrier requestRetrier;

    setUp(() {
      mockDio = MockDio();
      mockNetworkInfo = MockNetworkInfo();
      requestRetrier = NetworkRequestRetrier(
        dio: mockDio,
        networkInfo: mockNetworkInfo,
      );
    });

    test('retryRequest should complete when connection is restored', () async {
      final requestOptions = RequestOptions(path: 'test_path');
      when(mockNetworkInfo.onStatusChange).thenAnswer(
        (_) => Stream.fromIterable([true]),
      );
      when(
        mockDio.request(
          any,
          cancelToken: anyNamed('cancelToken'),
          data: anyNamed('data'),
          onReceiveProgress: anyNamed('onReceiveProgress'),
          onSendProgress: anyNamed('onSendProgress'),
          queryParameters: anyNamed('queryParameters'),
          options: anyNamed('options'),
        ),
      ).thenAnswer((_) async => Response(requestOptions: requestOptions));

      final response = await requestRetrier.retryRequest(requestOptions);

      expect(response, isA<Response>());
    });
  });

  group('NetworkInterceptor', () {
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

      // Reset GetIt and register mocks
      GetIt.instance.reset();
      GetIt.instance.registerSingleton<Dio>(mockDio, instanceName: 'interceptor');
      GetIt.instance.registerSingleton<LocalStorageManager>(
        mockLocalStorageManager,
      );

      networkInterceptor = NetworkInterceptor(
        requestRetrier: mockRequestRetrier,
      );
    });

    test('onRequest adds default headers', () {
      final options = RequestOptions(path: '/test');
      networkInterceptor.onRequest(options, mockRequestHandler);

      expect(options.headers['Content-Type'], 'application/json');
      expect(options.headers['x-api-key'], 'reqres-free-v1');
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onResponse calls next', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
        data: '{"key": "value"}',
      );
      networkInterceptor.onResponse(response, mockResponseHandler);

      verify(mockResponseHandler.next(response)).called(1);
    });

    test('onError handles BadRequest (400)', () async {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 400,
          data: {'error': 'Bad Request Message'},
        ),
      );

      await networkInterceptor.onError(error, mockErrorHandler);

      final captured = verify(mockErrorHandler.reject(captureAny)).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError.error, isA<BadRequestException>());
      expect(
        (rejectedError.error as BadRequestException).message,
        'Bad Request Message',
      );
    });

    test('onError handles Forbidden (403)', () async {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 403,
        ),
      );

      await networkInterceptor.onError(error, mockErrorHandler);

      final captured = verify(mockErrorHandler.reject(captureAny)).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError.error, isA<ForbiddenException>());
    });

    test('onError handles NotFound (404)', () async {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        response: Response(
          requestOptions: RequestOptions(path: '/test'),
          statusCode: 404,
        ),
      );

      await networkInterceptor.onError(error, mockErrorHandler);

      final captured = verify(mockErrorHandler.reject(captureAny)).captured;
      final rejectedError = captured.first as DioException;
      expect(rejectedError.error, isA<NotFoundException>());
    });

    test('onError handles ConnectionError by retrying', () async {
      final error = DioException(
        requestOptions: RequestOptions(path: '/test'),
        type: DioExceptionType.connectionError,
      );

      final retryResponse = Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 200,
      );

      when(mockRequestRetrier.retryRequest(any))
          .thenAnswer((_) async => retryResponse);

      await networkInterceptor.onError(error, mockErrorHandler);

      verify(mockRequestRetrier.retryRequest(error.requestOptions)).called(1);
      verify(mockErrorHandler.resolve(retryResponse)).called(1);
    });
  });
}