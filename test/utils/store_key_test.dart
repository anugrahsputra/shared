import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/domain/local_storage_manager.dart';
import 'package:shared/utils/store_key.dart';

import 'store_key_test.mocks.dart';

@GenerateMocks([LocalStorageManager])
void main() {
  late MockLocalStorageManager mockLocalStorageManager;
  late StoreKey storeKey;

  setUp(() {
    mockLocalStorageManager = MockLocalStorageManager();
    storeKey = StoreKey(localStorageManager: mockLocalStorageManager);
  });

  group('StoreKey', () {
    group('generateKey', () {
      test('should generate a 32-char key and save it to storage', () async {
        when(mockLocalStorageManager.writeToStorage(any, any))
            .thenAnswer((_) async {});

        final key = await storeKey.generateKey();

        expect(key.length, 32);
        verify(mockLocalStorageManager.writeToStorage('encryption_key', key))
            .called(1);
      });
    });

    group('getStoredKey', () {
      test('should return stored key if it exists', () async {
        const storedKey = 'existing_key_value_123456789012';
        when(mockLocalStorageManager.readFromStorage('encryption_key'))
            .thenAnswer((_) async => storedKey);

        final key = await storeKey.getStoredKey();

        expect(key, storedKey);
        verify(mockLocalStorageManager.readFromStorage('encryption_key'))
            .called(1);
        verifyNever(mockLocalStorageManager.writeToStorage(any, any));
      });

      test('should generate new key if storage is empty', () async {
        when(mockLocalStorageManager.readFromStorage('encryption_key'))
            .thenAnswer((_) async => null);
        when(mockLocalStorageManager.writeToStorage(any, any))
            .thenAnswer((_) async {});

        final key = await storeKey.getStoredKey();

        expect(key.length, 32);
        verify(mockLocalStorageManager.readFromStorage('encryption_key'))
            .called(1);
        verify(mockLocalStorageManager.writeToStorage('encryption_key', key))
            .called(1);
      });
    });

    group('createCacheCipher', () {
      test('should create a functional CacheCipher', () async {
        // Arrange
        const storedKey = '12345678901234567890123456789012'; // 32 chars
        when(mockLocalStorageManager.readFromStorage('encryption_key'))
            .thenAnswer((_) async => storedKey);

        // Act
        final cipher = await storeKey.createCacheCipher();

        // Assert - Test Encryption/Decryption round trip
        final plainText = Uint8List.fromList(utf8.encode('Hello World'));
        
        final encryptedStream = cipher.encrypt(plainText);
        final encrypted = await encryptedStream;
        
        expect(encrypted, isNot(plainText));
        
        final decryptedStream = cipher.decrypt(encrypted);
        final decrypted = await decryptedStream;
        
        expect(decrypted, plainText);
        expect(utf8.decode(decrypted), 'Hello World');
      });
    });
  });
}
