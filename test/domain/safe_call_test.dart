import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http_certificate_pinning/http_certificate_pinning.dart';
import 'package:shared/shared.dart';

void main() {
  group('SafeCall', () {
    group('call', () {
      test('should return Right with result when function succeeds', () async {
        Future<String> successFunction() async => 'success';
        final result = await safeCall(successFunction);
        expect(result, const Right('success'));
      });

      test('should return Left with ServerFailure when ServerException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: ServerException(message: 'server'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(ServerFailure(message: 'server')));
      });

      test('should return Left with NetworkFailure when NetworkException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: NetworkException(message: 'network'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(NetworkFailure(message: 'network')));
      });

      test('should return Left with CacheFailure when CacheException is thrown', () async {
        Future<String> errorFunction() async => throw CacheException(message: 'cache');
        final result = await safeCall(errorFunction);
        expect(result, const Left(CacheFailure(message: 'cache')));
      });

      test('should return Left with DatabaseFailure when DatabaseException is thrown', () async {
        Future<String> errorFunction() async => throw DatabaseException(message: 'db');
        final result = await safeCall(errorFunction);
        expect(result, const Left(DatabaseFailure(message: 'db')));
      });

      test('should return Left with UnauthorizedFailure when UnauthorizedException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: UnauthorizedException(message: 'unauthorized'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(UnauthorizedFailure(message: 'unauthorized')));
      });

       test('should return Left with RequestFailure when BadRequestException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: BadRequestException(message: 'bad'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(RequestFailure(message: 'bad')));
      });

      test('should return Left with ForbiddenFailure when ForbiddenException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: ForbiddenException(message: 'forbidden'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(ForbiddenFailure(message: 'forbidden')));
      });

      test('should return Left with RequestFailure when NotFoundException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: NotFoundException(message: 'notfound'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(RequestFailure(message: 'notfound')));
      });

      test('should return Left with AuthFailure when AuthFailure is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: AuthFailure(message: 'auth'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(AuthFailure(message: 'auth')));
      });

      test('should return Left with CertificateFailure when CertificateException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: const CertificateException('cert'),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(CertificateFailure(message: 'cert')));
      });

      test('should return Left with CertificateFailure when CertificateCouldNotBeVerifiedException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: CertificateCouldNotBeVerifiedException(Exception('couldnot')),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(CertificateFailure(message: 'CertificateCouldNotBeVerifiedException: Unable to verify certificates')));
      });

      test('should return Left with CertificateFailure when CertificateNotVerifiedException is wrapped in DioException', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: const CertificateNotVerifiedException(),
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(CertificateFailure(message: 'CertificateNotVerifiedException: Connection is not secure')));
      });

      test('should return Left with Failure.failure when UnknownException is thrown', () async {
        Future<String> errorFunction() async => throw UnknownException(message: 'unknown');
        final result = await safeCall(errorFunction);
        expect(result, const Left(Failure.failure(message: 'unknown')));
      });

      test('should return Left with Failure.failure for other DioException errors', () async {
        Future<String> errorFunction() async => throw DioException(
              requestOptions: RequestOptions(),
              error: 'some other error',
            );
        final result = await safeCall(errorFunction);
        expect(result, const Left(Failure.failure(message: 'Unknown Dio error')));
      });
    });
  });
}