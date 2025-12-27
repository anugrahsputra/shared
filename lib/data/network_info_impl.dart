import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:shared/domain/network_info.dart';

class NetworkInfoImpl implements NetworkInfo {
  NetworkInfoImpl(this.connectionChecker);
  final InternetConnectionChecker connectionChecker;

  @override
  Future<bool> get isConnected => connectionChecker.hasConnection;

  @override
  Stream<bool> get onStatusChange => connectionChecker.onStatusChange.map(
    (status) => status == InternetConnectionStatus.connected,
  );
}
