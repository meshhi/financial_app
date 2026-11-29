import 'package:cupertino_ui/cupertino_ui.dart';
import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

Widget _app(GoRouter router) {
  return MaterialApp.router(
    theme: AppTheme.light,
    locale: const Locale('ru'),
    supportedLocales: AppLocalizations.supportedLocales,
    localizationsDelegates: [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    routerConfig: router,
  );
}

class _Screen extends StatelessWidget {
  const _Screen(this.label, {this.showBackButton = false});

  final String label;
  final bool showBackButton;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: showBackButton ? navigationBackLeading(context) : null,
        title: Text(label),
      ),
      body: Center(child: Text('body:$label')),
    );
  }
}

void main() {
  test('fallbackPathFor возвращает родителя вложенного маршрута', () {
    expect(fallbackPathFor('/accounts'), '/');
    expect(fallbackPathFor('/accounts/new'), '/accounts');
    expect(fallbackPathFor('/accounts/42/edit'), '/accounts/42');
    expect(fallbackPathFor('/transactions/new'), '/transactions');
    expect(fallbackPathFor('/categories'), '/settings');
    expect(fallbackPathFor('/analytics'), '/report');
  });

  test('fallbackPathFor не возвращает родителя для корневых вкладок', () {
    for (final path in ['/', '/report', '/plan', '/settings']) {
      expect(fallbackPathFor(path), isNull, reason: path);
    }
  });

  testWidgets('стрелка возвращает на предыдущий экран из стека', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => NoTransitionPage(
            child: Builder(
              builder: (context) => Scaffold(
                appBar: AppBar(title: const Text('root')),
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => context.push('/details'),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/details',
          pageBuilder: (context, state) => const CupertinoPage(
            child: _Screen('details', showBackButton: true),
          ),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    expect(find.text('body:details'), findsOneWidget);
    expect(find.byType(NavigationBackButton), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('root'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(tester.takeException(), isNull);
  });

  testWidgets('свайп от левого края возвращает на предыдущий экран', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          pageBuilder: (context, state) => NoTransitionPage(
            child: Builder(
              builder: (context) => Scaffold(
                appBar: AppBar(title: const Text('root')),
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => context.push('/details'),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/details',
          pageBuilder: (context, state) => const CupertinoPage(
            child: _Screen('details', showBackButton: true),
          ),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await tester.dragFrom(const Offset(4, 400), const Offset(320, 0));
    await tester.pumpAndSettle();

    expect(find.text('root'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/');
    expect(tester.takeException(), isNull);
  });

  testWidgets('прямая ссылка возвращается к родительскому маршруту', (
    tester,
  ) async {
    final router = GoRouter(
      initialLocation: '/accounts/new',
      routes: [
        GoRoute(
          path: '/accounts/new',
          pageBuilder: (context, state) => const CupertinoPage(
            child: _Screen('editor', showBackButton: true),
          ),
        ),
        GoRoute(
          path: '/accounts',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: _Screen('accounts')),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    expect(router.canPop(), isFalse);
    expect(find.byType(NavigationBackButton), findsOneWidget);

    await tester.tap(find.byType(AppBackButton));
    await tester.pumpAndSettle();

    expect(find.text('body:accounts'), findsOneWidget);
    expect(router.routerDelegate.currentConfiguration.uri.path, '/accounts');
    expect(tester.takeException(), isNull);
  });

  testWidgets('на корневой вкладке стрелка не отображается', (tester) async {
    final router = GoRouter(
      initialLocation: '/plan',
      routes: [
        GoRoute(
          path: '/plan',
          pageBuilder: (context, state) =>
              NoTransitionPage(child: _Screen('plan', showBackButton: true)),
        ),
      ],
    );

    await tester.pumpWidget(_app(router));
    await tester.pumpAndSettle();

    expect(router.canPop(), isFalse);
    expect(find.byType(NavigationBackButton), findsNothing);
    expect(find.byType(AppBackButton), findsNothing);
    expect(
      find.byWidgetPredicate(
        (widget) => widget is AppBar && widget.leading == null,
      ),
      findsOneWidget,
    );
    expect(tester.getTopLeft(find.text('plan')).dx, lessThan(40));
    expect(tester.takeException(), isNull);
  });
}
