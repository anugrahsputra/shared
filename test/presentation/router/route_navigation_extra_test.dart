import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/presentation/router/route_navigation.dart';

void main() {
  group('RouteNavigation Complete', () {
    testWidgets('isCurrentPage returns true if it is the current route', (tester) async {
      bool? result;
      await tester.pumpWidget(MaterialApp(
        onGenerateRoute: (settings) => MaterialPageRoute(
          settings: settings,
          builder: (context) {
            result = RouteNavigation.isCurrentPage(context);
            return const Scaffold();
          },
        ),
      ));
      expect(result, isTrue);
    });

    testWidgets('canPop and back work correctly', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) {
          return Scaffold(
            body: ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Page 2'))));
              },
              child: const Text('Push'),
            ),
          );
        }),
      ));

      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();

      final context2 = tester.element(find.text('Page 2'));
      expect(RouteNavigation.canPop(context2), isTrue);

      RouteNavigation.back(context2);
      await tester.pumpAndSettle();

      expect(find.text('Page 2'), findsNothing);
    });

    testWidgets('push uses correct page', (tester) async {
       await tester.pumpWidget(MaterialApp(
        home: Builder(builder: (context) {
          return Scaffold(
            body: ElevatedButton(
              onPressed: () {
                RouteNavigation.push(context, const Text('Target Page'));
              },
              child: const Text('Push'),
            ),
          );
        }),
      ));

      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();
      expect(find.text('Target Page'), findsOneWidget);
    });
  });
}
