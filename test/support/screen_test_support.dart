import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Тестовый Router с экранами, на которые редакторы переходят после сохранения.
GoRouter buildTestRouter(Widget child, {String initialLocation = '/edit'}) {
  Widget placeholder(String label) =>
      Scaffold(body: Center(child: Text(label)));

  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(path: initialLocation, builder: (context, state) => child),
      GoRoute(
        path: '/transactions',
        builder: (context, state) => placeholder('transactions'),
      ),
      GoRoute(
        path: '/accounts',
        builder: (context, state) => placeholder('accounts'),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => placeholder('categories'),
      ),
    ],
  );
}

/// Приложение с маршрутизацией и локализацией для widget-тестов экранов.
Widget buildRoutedScreenApp({
  required Widget child,
  required List<Override> overrides,
  String locale = 'ru',
  String initialLocation = '/edit',
}) {
  return ProviderScope(
    overrides: overrides,
    child: MaterialApp.router(
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      locale: Locale(locale),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      routerConfig: buildTestRouter(child, initialLocation: initialLocation),
      builder: (context, appChild) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: true),
        child: appChild!,
      ),
    ),
  );
}
