import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/domain/local_storage_manager.dart';

import 'local_storage_manager_test.mocks.dart';

@GenerateMocks([FlutterSecureStorage])
void main() {
  late MockFlutterSecureStorage mockStorage;
  late LocalStorageManagerImpl localStorageManager;

  setUp(() {
    mockStorage = MockFlutterSecureStorage();
    localStorageManager = LocalStorageManagerImpl(storage: mockStorage);
  });

  group('LocalStorageManagerImpl', () {
    test('writeToStorage should call storage.write', () async {
      when(mockStorage.write(
        key: anyNamed('key'),
        value: anyNamed('value'),
        aOptions: anyNamed('aOptions'),
        iOptions: anyNamed('iOptions'),
      )).thenAnswer((_) async {});

      await localStorageManager.writeToStorage('key', 'value');

      verify(mockStorage.write(
        key: 'key',
        value: 'value',
        aOptions: anyNamed('aOptions'),
        iOptions: anyNamed('iOptions'),
      )).called(1);
    });

    test('readFromStorage should call storage.read', () async {
      when(mockStorage.read(
        key: anyNamed('key'),
        aOptions: anyNamed('aOptions'),
        iOptions: anyNamed('iOptions'),
      )).thenAnswer((_) async => 'value');

      final result = await localStorageManager.readFromStorage('key');

      expect(result, 'value');
      verify(mockStorage.read(
        key: 'key',
        aOptions: anyNamed('aOptions'),
        iOptions: anyNamed('iOptions'),
      )).called(1);
    });

    test('deleteFromStorage should call storage.delete', () async {
      when(mockStorage.delete(
        key: anyNamed('key'),
        aOptions: anyNamed('aOptions'),
        iOptions: anyNamed('iOptions'),
      )).thenAnswer((_) async {});

      await localStorageManager.deleteFromStorage('key');

      verify(mockStorage.delete(
        key: 'key',
        aOptions: anyNamed('aOptions'),
        iOptions: anyNamed('iOptions'),
      )).called(1);
    });
  });
}
