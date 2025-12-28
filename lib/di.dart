import 'package:dio/dio.dart';
import 'package:dio_cache_interceptor/dio_cache_interceptor.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/services.dart';
import 'package:get_it/get_it.dart';
import 'package:http_cache_hive_store/http_cache_hive_store.dart';
import 'package:http_certificate_pinning/http_certificate_pinning.dart';
import 'package:internet_connection_checker/internet_connection_checker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sentry_dio/sentry_dio.dart';
import 'package:shared/shared.dart';

final GetIt di = GetIt.instance;

Future<void> sharedModule() async {
  final dir = await getTemporaryDirectory();
  di
    ..registerLazySingleton(() => InternetConnectionChecker.createInstance())
    ..registerLazySingleton<NetworkInfo>(() => NetworkInfoImpl(di()))
    ..registerFactory<FlutterSecureStorage>(() => const FlutterSecureStorage())
    ..registerFactory<NetworkClient>(() => NetworkClientImpl(dio: di<Dio>()))
    ..registerLazySingleton<LocalStorageManager>(
      () => LocalStorageManagerImpl(storage: di<FlutterSecureStorage>()),
    )
    ..registerLazySingleton<StoreKey>(
      () => StoreKey(localStorageManager: di<LocalStorageManager>()),
    )
    ..registerFactory<Dio>(
      () => Dio(
        BaseOptions(
          connectTimeout: const Duration(seconds: 35),
          receiveTimeout: const Duration(seconds: 35),
          sendTimeout: const Duration(seconds: 35),
        ),
      ),
      instanceName: 'interceptor',
    )
    ..registerFactory<Dio>(
      () =>
          Dio(
              BaseOptions(
                connectTimeout: const Duration(seconds: 35),
                receiveTimeout: const Duration(seconds: 35),
                sendTimeout: const Duration(seconds: 35),
              ),
            )
            ..addSentry(captureFailedRequests: true)
            ..interceptors.addAll([
              LoggingInterceptor(),
              AuthInterceptor(),
              NetworkInterceptor(),
              CertificatePinningInterceptor(),
              DioCacheInterceptor(
                options: CacheOptions(
                  store: HiveCacheStore(dir.path),
                  priority: CachePriority.high,
                  policy: CachePolicy.forceCache,
                  maxStale: const Duration(days: 7),
                  cipher: CacheCipher(
                    encrypt: (byte) async {
                      final key = await di<StoreKey>().getStoredKey();
                      final iv = encrypt.IV.fromSecureRandom(16);
                      final encrypter = encrypt.Encrypter(
                        encrypt.AES(encrypt.Key.fromUtf8(key)),
                      );
                      final encrypted = encrypter.encryptBytes(
                        Uint8List.fromList(byte),
                        iv: iv,
                      );
                      return [...iv.bytes, ...encrypted.bytes];
                    },
                    decrypt: (byte) async {
                      final key = await di<StoreKey>().getStoredKey();
                      final iv = encrypt.IV(
                        Uint8List.fromList(byte.sublist(0, 16)),
                      );
                      final encryptedData = Uint8List.fromList(
                        byte.sublist(16),
                      );
                      final encrypter = encrypt.Encrypter(
                        encrypt.AES(encrypt.Key.fromUtf8(key)),
                      );
                      final encrypted = encrypt.Encrypted(encryptedData);
                      final decryptedBytes = encrypter.decryptBytes(
                        encrypted,
                        iv: iv,
                      );
                      return decryptedBytes;
                    },
                  ),
                ),
              ),
            ]),
    );
}
