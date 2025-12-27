import 'package:flutter_test/flutter_test.dart';
import 'package:logging/logging.dart';
import 'package:shared/utils/default_logging.dart';

void main() {
  group('DefaultLogging', () {
    test('initialize should set logger level and attach listener', () async {
      // We can't easily test the 'log' output as it's a global function from dart:developer
      // but we can test that it initializes and sets the level.
      
      await DefaultLogging.initialize(showLog: true);
      expect(Logger.root.level, Level.ALL);
      expect(DefaultLogging.isInitialize, isTrue);

      // Re-initialize shouldn't crash
      await DefaultLogging.initialize(showLog: false);
    });

    test('logger should handle different levels', () {
      DefaultLogging.initialize(showLog: true);
      
      final logger = Logger('TestLogger');
      
      // These should trigger the listener code paths
      logger.fine('fine message');
      logger.info('info message');
      logger.warning('warning message');
      logger.severe('severe message', Exception('error'), StackTrace.current);
      logger.shout('shout message');
      logger.config('config message');
      logger.finer('finer message');
      logger.finest('finest message');
    });
  });
}
