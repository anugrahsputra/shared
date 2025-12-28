import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/shared.dart';

import '../mock.dart';

void main() {
  group('LoggingInterceptor', () {
    late MockRequestInterceptorHandler mockRequestHandler;
    late MockResponseInterceptorHandler mockResponseHandler;
    late LoggingInterceptor loggingInterceptor;

    setUp(() {
      mockRequestHandler = MockRequestInterceptorHandler();
      mockResponseHandler = MockResponseInterceptorHandler();
      loggingInterceptor = LoggingInterceptor();
    });

    test('onRequest logs FormData correctly', () {
      final formData = FormData.fromMap({
        'field1': 'value1',
        'file1': MultipartFile.fromString('content', filename: 'test.txt'),
      });
      final options = RequestOptions(path: '/test', method: 'POST', data: formData);
      
      loggingInterceptor.onRequest(options, mockRequestHandler);
      // We verify it calls next, implying it didn't crash during logging
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onRequest logs List data correctly', () {
      final options = RequestOptions(path: '/test', method: 'POST', data: ['a', 'b']);
      loggingInterceptor.onRequest(options, mockRequestHandler);
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onRequest handles data that cannot be formatted', () {
      final options = RequestOptions(path: '/test', method: 'POST', data: 123);
      loggingInterceptor.onRequest(options, mockRequestHandler);
      verify(mockRequestHandler.next(options)).called(1);
    });

    test('onResponse handles 304 and String decoding', () {
      final response = Response(
        requestOptions: RequestOptions(path: '/test'),
        statusCode: 304,
        data: '{"key": "value"}',
      );
      loggingInterceptor.onResponse(response, mockResponseHandler);
      verify(mockResponseHandler.next(response)).called(1);
    });
  });
}
