import 'package:dio/dio.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:mockito/annotations.dart';
import 'package:shared/shared.dart';
import 'package:shared/domain/network_info.dart';

export 'mock.mocks.dart';

@GenerateNiceMocks([
  MockSpec<NetworkClient>(),
  MockSpec<NetworkInterceptor>(),
  MockSpec<NetworkRequestRetrier>(),
  MockSpec<IsolateParser>(),
  MockSpec<Dio>(),
  MockSpec<InternetConnectionChecker>(),
  MockSpec<RequestInterceptorHandler>(),
  MockSpec<ResponseInterceptorHandler>(),
  MockSpec<ErrorInterceptorHandler>(),
  MockSpec<LocalStorageManager>(),
  MockSpec<NetworkInfo>(),
])
void main(List<String> args) {}
