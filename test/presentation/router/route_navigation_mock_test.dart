import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mockito/annotations.dart';
import 'package:mockito/mockito.dart';
import 'package:shared/presentation/router/route_navigation.dart';

import 'route_navigation_mock_test.mocks.dart';

@GenerateMocks([BuildContext])
void main() {
  group('RouteNavigation Mocks', () {
    test('canNavigate returns false if context is not mounted', () {
      final mockContext = MockBuildContext();
      when(mockContext.mounted).thenReturn(false);
      
      expect(RouteNavigation.canNavigate(mockContext), isFalse);
    });

    test('push returns early if canNavigate is false', () {
      final mockContext = MockBuildContext();
      when(mockContext.mounted).thenReturn(false);
      
      // Should return early and not crash/call Navigator
      RouteNavigation.push(mockContext, const SizedBox());
      verify(mockContext.mounted).called(1);
    });
  });
}
