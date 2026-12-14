import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:smart_drone_inspection/shared/widgets/app_back_button.dart';

void main() {
  group('AppBackButton', () {
    testWidgets('navigates to fallbackRoute when opened with empty stack', (
      tester,
    ) async {
      final router = GoRouter(
        initialLocation: '/inspections/insp-1',
        routes: [
          GoRoute(
            path: '/inspections',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('Inspections list'))),
          ),
          GoRoute(
            path: '/inspections/:id',
            builder: (context, state) => Scaffold(
              appBar: AppBar(
                leading: const AppBackButton(fallbackRoute: '/inspections'),
                title: const Text('Inspection Detail'),
              ),
              body: const SizedBox(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      expect(find.byType(AppBackButton), findsOneWidget);
      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();

      expect(find.text('Inspections list'), findsOneWidget);
    });

    testWidgets('pops prior route when stack has history', (tester) async {
      final router = GoRouter(
        initialLocation: '/home',
        routes: [
          GoRoute(
            path: '/home',
            builder: (context, state) => Scaffold(
              body: Center(
                child: FilledButton(
                  onPressed: () => context.push('/inspections/insp-1'),
                  child: const Text('Open detail'),
                ),
              ),
            ),
          ),
          GoRoute(
            path: '/inspections',
            builder: (context, state) =>
                const Scaffold(body: Center(child: Text('Inspections list'))),
          ),
          GoRoute(
            path: '/inspections/:id',
            builder: (context, state) => Scaffold(
              appBar: AppBar(
                leading: const AppBackButton(fallbackRoute: '/inspections'),
                title: const Text('Inspection Detail'),
              ),
              body: const SizedBox(),
            ),
          ),
        ],
      );
      addTearDown(router.dispose);

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Open detail'));
      await tester.pumpAndSettle();
      expect(find.text('Inspection Detail'), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();

      expect(find.text('Open detail'), findsOneWidget);
      expect(find.text('Inspections list'), findsNothing);
    });

    testWidgets('pushRouteOrPage falls back cleanly without GoRouter', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (context) => FilledButton(
                onPressed: () => pushRouteOrPage(
                  context,
                  location: '/inspections/insp-1/chat',
                  fallbackBuilder: (_) => Scaffold(
                    appBar: AppBar(
                      leading: const AppBackButton(
                        fallbackRoute: '/inspections/insp-1',
                      ),
                      title: const Text('Chat screen'),
                    ),
                  ),
                ),
                child: const Text('Open chat'),
              ),
            ),
          ),
        ),
      );

      await tester.tap(find.text('Open chat'));
      await tester.pumpAndSettle();
      expect(find.text('Chat screen'), findsOneWidget);

      await tester.tap(find.byType(AppBackButton));
      await tester.pumpAndSettle();
      expect(find.text('Open chat'), findsOneWidget);
    });
  });
}
