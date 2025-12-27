import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared/shared.dart';

void main() {
  group('RouteNavigation', () {
    testWidgets('canPop returns true if navigator can pop', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const Scaffold(body: Text('Second Page'))),
                );
              },
              child: const Text('Go'),
            ),
          ),
        ),
      );

      // Initially home page, cannot pop
      final context = tester.element(find.byType(ElevatedButton));
      expect(RouteNavigation.canPop(context), isFalse);

      // Navigate to second page
      await tester.tap(find.byType(ElevatedButton));
      await tester.pumpAndSettle();

      // Now on second page, can pop
      final secondPageContext = tester.element(find.text('Second Page'));
      expect(RouteNavigation.canPop(secondPageContext), isTrue);
    });

    testWidgets('isCurrentPage returns true if it is the top route', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const Scaffold(body: Text('Home')),
        ),
      );

      final context = tester.element(find.text('Home'));
      expect(RouteNavigation.isCurrentPage(context), isTrue);
    });

    testWidgets('canNavigate returns true if context is mounted', (tester) async {
      await tester.pumpWidget(
        MaterialApp(
          home: const Scaffold(body: Text('Home')),
        ),
      );

      final context = tester.element(find.text('Home'));
      expect(RouteNavigation.canNavigate(context), isTrue);
    });

    testWidgets('back calls Navigator.pop', (tester) async {
      bool popped = false;
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () async {
                final result = await Navigator.of(context).push<bool>(
                  MaterialPageRoute(
                    builder: (secondContext) => Scaffold(
                      body: ElevatedButton(
                        onPressed: () => RouteNavigation.back(secondContext, true),
                        child: const Text('Back'),
                      ),
                    ),
                  ),
                );
                popped = result ?? false;
              },
              child: const Text('Go'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Go'));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Back'));
      await tester.pumpAndSettle();

      expect(popped, isTrue);
      expect(find.text('Go'), findsOneWidget);
    });

    testWidgets('push navigates to the given page (Android)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.android;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => RouteNavigation.push(
                context,
                const Scaffold(body: Text('Pushed Page')),
              ),
              child: const Text('Push'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();

      expect(find.text('Pushed Page'), findsOneWidget);
      
      // Reset
      debugDefaultTargetPlatformOverride = null;
    });

    testWidgets('push navigates to the given page (iOS)', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.iOS;
      
      await tester.pumpWidget(
        MaterialApp(
          home: Builder(
            builder: (context) => ElevatedButton(
              onPressed: () => RouteNavigation.push(
                context,
                const Scaffold(body: Text('Pushed Page iOS')),
              ),
              child: const Text('Push'),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Push'));
      await tester.pumpAndSettle();

      expect(find.text('Pushed Page iOS'), findsOneWidget);
      
      // Reset
      debugDefaultTargetPlatformOverride = null;
    });
  });
}
