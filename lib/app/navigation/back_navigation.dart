import 'package:finance_app/design_system/design_system.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

/// Возврат на предыдущий экран с запасным маршрутом для прямых ссылок.
///
/// Основной сценарий — `pop()` из стека `GoRouter`. Если экран открыт
/// напрямую (например, по внешней ссылке или в тесте), предыдущего маршрута
/// нет и используется родительский путь из [fallbackPathFor].
String? fallbackPathFor(String path) {
  final segments = Uri.parse(path).pathSegments;
  if (segments.isEmpty) return null;

  return switch (segments.first) {
    'accounts' => switch (segments.length) {
      1 => '/',
      2 when segments[1] == 'new' => '/accounts',
      3 when segments[2] == 'edit' => '/accounts/${segments[1]}',
      _ => '/accounts',
    },
    'transactions' => segments.length == 1 ? '/' : '/transactions',
    'overview' => '/transactions',
    'categories' || 'budgets' || 'recurring' || 'export' => '/settings',
    'analytics' => '/report',
    _ => null,
  };
}

void navigateBack(BuildContext context) {
  final router = GoRouter.maybeOf(context);
  if (router == null) return;

  if (router.canPop()) {
    router.pop();
    return;
  }
  final target = fallbackPathFor(
    router.routerDelegate.currentConfiguration.uri.path,
  );
  if (target != null) router.go(target);
}

/// Стрелка назад в заголовке вложенного экрана.
///
/// На корневых вкладках (`/`, `/report`, `/plan`, `/settings`) хелпер
/// возвращает `null`, поэтому кнопка не отображается.
class NavigationBackButton extends StatelessWidget {
  const NavigationBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    final router = GoRouter.maybeOf(context);
    if (router == null) return const SizedBox.shrink();

    final target = fallbackPathFor(
      router.routerDelegate.currentConfiguration.uri.path,
    );
    if (!router.canPop() && target == null) return const SizedBox.shrink();

    return AppBackButton(onPressed: () => navigateBack(context));
  }
}
