import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared/utils/debouncer.dart';

void main() {
  group('debounce', () {
    test('should debounce events', () async {
      final controller = StreamController<int>();
      final results = <int>[];

      final transformer = debounce<int>(const Duration(milliseconds: 100));
      
      final subscription = transformer(
        controller.stream, 
        (event) => Stream.value(event)
      ).listen(results.add);

      controller.add(1);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      controller.add(2);
      await Future<void>.delayed(const Duration(milliseconds: 50));
      controller.add(3);
      
      // Wait for debounce duration
      await Future<void>.delayed(const Duration(milliseconds: 150));
      
      controller.add(4);
      await Future<void>.delayed(const Duration(milliseconds: 150));

      await subscription.cancel();
      await controller.close();

      // 1 and 2 should be skipped because they were followed by another event within 100ms
      // 3 should be emitted (last of the burst)
      // 4 should be emitted (isolated)
      expect(results, [3, 4]);
    });
  });
}
