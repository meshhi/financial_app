import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../design_system/design_system.dart';
import '../../../l10n/app_localizations.dart';
import '../../accounts/accounts.dart';
import '../../currencies/currencies.dart';
import '../application/home_providers.dart';
import '../domain/home_transaction_item.dart';
import 'add_transaction_sheet.dart';
import 'widgets/active_accounts_section.dart';
import 'widgets/home_hero.dart';
import 'widgets/transactions_section.dart';
import 'widgets/your_money_section.dart';

abstract final class HomeLayout {
  static const heroHeight = 300.0;
  static const panelTop = 274.0;
  static const panelRadius = 30.0;
  static const panelInset = 7.0;
  static const maxContentWidth = 760.0;
}

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _scrollController = ScrollController();
  bool _scrolledPastHero = false;

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_handleScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_handleScroll)
      ..dispose();
    super.dispose();
  }

  void _handleScroll() {
    final scrolled = _scrollController.offset > HomeLayout.heroHeight - 70;
    if (scrolled != _scrolledPastHero) {
      setState(() => _scrolledPastHero = scrolled);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final summary = ref.watch(homeSummaryProvider);
    final balances = ref.watch(accountBalancesProvider);
    final currencies = ref.watch(currenciesProvider);
    final transactions = ref.watch(homeTransactionsProvider);
    final period = ref.watch(homePeriodProvider);
    final expanded = ref.watch(accountsExpandedProvider).value ?? false;
    final now = ref.watch(clockProvider)();

    final overlayStyle = _scrolledPastHero
        ? (colors.isDark
              ? SystemUiOverlayStyle.light
              : SystemUiOverlayStyle.dark)
        : SystemUiOverlayStyle.light;

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: overlayStyle.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: colors.navBackground,
        systemNavigationBarIconBrightness: colors.isDark
            ? Brightness.light
            : Brightness.dark,
      ),
      child: AppScaffold(
        body: SingleChildScrollView(
          controller: _scrollController,
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                height: HomeLayout.heroHeight,
                child: HomeHero(
                  summary: summary,
                  period: period,
                  now: now,
                  onPeriodSelected: (value) =>
                      ref.read(homePeriodProvider.notifier).select(value),
                  onAvatarTap: () => context.go('/settings'),
                  onNotificationsTap: _showNoNotifications,
                  onRetry: () => ref.invalidate(homeSummaryProvider),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(top: HomeLayout.panelTop),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: HomeLayout.panelInset,
                  ),
                  child: Center(
                    child: ConstrainedBox(
                      key: const Key('home-content'),
                      constraints: const BoxConstraints(
                        maxWidth: HomeLayout.maxContentWidth,
                      ),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: colors.panel,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(HomeLayout.panelRadius),
                          ),
                        ),
                        child: LayoutBuilder(
                          builder: (context, constraints) {
                            final horizontal = constraints.maxWidth >= 600
                                ? 24.0
                                : 16.0;
                            return Padding(
                              padding: EdgeInsets.fromLTRB(
                                horizontal,
                                AppSpacing.section,
                                horizontal,
                                AppSpacing.section,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  YourMoneySection(
                                    summary: summary,
                                    onDetails: () => context.go('/report'),
                                    onRetry: () =>
                                        ref.invalidate(homeSummaryProvider),
                                  ),
                                  const SizedBox(height: AppSpacing.section),
                                  ActiveAccountsSection(
                                    balances: balances,
                                    currencies: currencies,
                                    expanded: expanded,
                                    onToggle: _toggleAccounts,
                                    onRetry: () =>
                                        ref.invalidate(accountBalancesProvider),
                                    onAddAccount: () =>
                                        context.go('/accounts/new'),
                                    onOpenAccount: (item) => context.go(
                                      '/accounts/${item.account.id}',
                                    ),
                                    onShowAll: () => context.go('/accounts'),
                                  ),
                                  const SizedBox(height: AppSpacing.section),
                                  TransactionsSection(
                                    items: transactions,
                                    period: period,
                                    now: now,
                                    onPeriodSelected: (value) => ref
                                        .read(homePeriodProvider.notifier)
                                        .select(value),
                                    onRetry: () => ref.invalidate(
                                      homeTransactionsProvider,
                                    ),
                                    onShowAll: () =>
                                        context.go('/transactions'),
                                    onOpen: _openTransaction,
                                    onAdd: _openAddSheet,
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _toggleAccounts() async {
    try {
      await ref.read(accountsExpandedProvider.notifier).toggle();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            AppLocalizations.of(context).homeAccountsExpandSaveError,
          ),
        ),
      );
    }
  }

  Future<void> _openAddSheet() async {
    final kind = await showAddTransactionSheet(context);
    if (kind == null || !mounted) return;
    context.go('/transactions/new?kind=${kind.name}');
  }

  void _openTransaction(HomeTransactionItem item) {
    context.go('/transactions/${item.record.id}/edit');
  }

  void _showNoNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppLocalizations.of(context).homeNotificationsEmpty),
      ),
    );
  }
}
