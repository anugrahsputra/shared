import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('IsolateParser', () {
    test('parseInBackground should return parsed data', () async {
      final json = {'key': 'value'};
      String converter(Map<String, dynamic> json) => json['key'] as String;
      final parser = IsolateParser<String>(json, converter);

      final result = await parser.parseInBackground();

      expect(result, 'value');
    });
  });

  group('IsolateListParser', () {
    test('parseInBackground should return parsed list', () async {
      final list = [{'key': 'v1'}, {'key': 'v2'}];
      String converter(Map<String, dynamic> json) => json['key'] as String;
      final parser = IsolateListParser<String>(list, converter);

      final result = await parser.parseInBackground();

      expect(result, ['v1', 'v2']);
    });
  });
}