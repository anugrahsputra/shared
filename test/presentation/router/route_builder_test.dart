import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('RouteBuilder', () {
    final Widget testPage = Container();
    const RouteSettings testSettings = RouteSettings(name: '/test');

    testWidgets('buildMaterialPageRoute returns MaterialPageRoute with correct properties', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
        final route = RouteBuilder.buildMaterialPageRoute(
          page: testPage,
          settings: testSettings,
          fullscreenDialog: true,
        );

        expect(route, isA<MaterialPageRoute>());
        expect(route.settings, testSettings);
        expect(route.fullscreenDialog, isTrue);
        
        // Verify builder returns the correct page
        final result = route.builder(context);
        expect(result, testPage);
        return Container();
      })));
    });

    testWidgets('buildCupertinoPageRoute returns CupertinoPageRoute with correct properties', (tester) async {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) {
        final route = RouteBuilder.buildCupertinoPageRoute(
          page: testPage,
          settings: testSettings,
          fullscreenDialog: true,
        );

        expect(route, isA<CupertinoPageRoute>());
        expect(route.settings, testSettings);
        expect(route.fullscreenDialog, isTrue);

        // Verify builder returns the correct page
        final result = route.builder(context);
        expect(result, testPage);
        return Container();
      })));
    });

    test('RouteTransition values are correct', () {
      expect(RouteTransition.values.length, 7);
      expect(RouteTransition.slideRight.index, 0);
      expect(RouteTransition.slideLeft.index, 1);
      expect(RouteTransition.slideUp.index, 2);
      expect(RouteTransition.slideDown.index, 3);
      expect(RouteTransition.fade.index, 4);
      expect(RouteTransition.scale.index, 5);
      expect(RouteTransition.none.index, 6);
    });
  });
}
