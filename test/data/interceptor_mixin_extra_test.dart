import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/data/interceptor_mixin.dart';

class TestInterceptor extends Interceptor with InterceptorMixin {}

void main() {
  group('InterceptorMixin Extra', () {
    test('isUnknownError returns false if error is NOT null', () {
      final interceptor = TestInterceptor();
      final err = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.unknown,
        error: Exception('some error'),
      );
      expect(interceptor.isUnknownError(err), isFalse);
    });
  });
}
