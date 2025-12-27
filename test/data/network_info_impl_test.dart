import 'package:flutter_test/flutter_test.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/data/network_info_impl.dart';

import 'network_info_impl_test.mocks.dart';

@GenerateMocks([InternetConnectionChecker])
void main() {
  late NetworkInfoImpl networkInfo;
  late MockInternetConnectionChecker mockDataConnectionChecker;

  setUp(() {
    mockDataConnectionChecker = MockInternetConnectionChecker();
    networkInfo = NetworkInfoImpl(mockDataConnectionChecker);
  });

  group('isConnected', () {
    test(
      'should forward the call to DataConnectionChecker.hasConnection',
      () async {
        // arrange
        final tHasConnectionFuture = Future.value(true);
        when(mockDataConnectionChecker.hasConnection)
            .thenAnswer((_) => tHasConnectionFuture);
        // act
        final result = networkInfo.isConnected;
        // assert
        verify(mockDataConnectionChecker.hasConnection);
        expect(result, tHasConnectionFuture);
      },
    );
  });

  group('onStatusChange', () {
    test(
      'should emit true when status is connected',
      () async {
        // arrange
        when(mockDataConnectionChecker.onStatusChange)
            .thenAnswer((_) => Stream.value(InternetConnectionStatus.connected));
        // act
        final result = networkInfo.onStatusChange;
        // assert
        expect(result, emits(true));
      },
    );

    test(
      'should emit false when status is disconnected',
      () async {
        // arrange
        when(mockDataConnectionChecker.onStatusChange)
            .thenAnswer((_) => Stream.value(InternetConnectionStatus.disconnected));
        // act
        final result = networkInfo.onStatusChange;
        // assert
        expect(result, emits(false));
      },
    );
  });
}
