import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('Exceptions', () {
    test('ServerException should have correct message and toString', () {
      final exception = ServerException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('NetworkException should have correct message and toString', () {
      final exception = NetworkException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('UnauthorizedException should have correct message and toString', () {
      final exception = UnauthorizedException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('BadRequestException should have correct message and toString', () {
      final exception = BadRequestException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('ForbiddenException should have correct message and toString', () {
      final exception = ForbiddenException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('NotFoundException should have correct message and toString', () {
      final exception = NotFoundException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('CacheException should have correct message and toString', () {
      final exception = CacheException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('DatabaseException should have correct message and toString', () {
      final exception = DatabaseException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });

    test('UnknownException should have correct message and toString', () {
      final exception = UnknownException(message: 'error');
      expect(exception.message, 'error');
      expect(exception.toString(), 'error');
    });
  });
}
