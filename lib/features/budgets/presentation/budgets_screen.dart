import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/features/categories/categories.dart';
import 'package:finance_app/features/currencies/currencies.dart';
import 'package:finance_app/features/home/home.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../core/services/id_generator.dart';
import '../../../shared/formatters/money_formatter.dart';
import '../../../shared/localization/error_labels.dart';
import '../../../shared/ui/sheet_text_field.dart';
import '../../../shared/ui/user_feedback.dart';
import '../application/plan_summary_service.dart';
import '../domain/budget.dart';
import '../domain/budget_progress.dart';
import 'budgets_controller.dart';

class BudgetsScreen extends ConsumerWidget {
  const BudgetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final period = ref.watch(homePeriodProvider);
    final now = ref.watch(clockProvider)();
    final month = ref.watch(currentMonthProvider);
    final budgets = ref.watch(budgetsProvider(month));
    final plan = ref.watch(planDataProvider);
    // Шторка бюджета читает валюты и категории через ref.read: заранее
    // инициализируем провайдеры, чтобы первое чтение не вернуло AsyncLoading.
    ref.watch(currenciesProvider);
    ref.watch(categoriesProvider);

    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.navPlan),
        actions: [
          AppIconButton(
            icon: Icons.add_rounded,
            tooltip: l10n.planAddBudget,
            onPressed: () => _showAddSheet(context, ref, month),
          ),
        ],
      ),
      body: AppConstrainedListView(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.periodSelectTooltip,
                  style: AppTypography.label.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ),
              AppPeriodSelector<HomePeriod>(
                label: period.label(now, locale: l10n.localeName),
                selected: period,
                options: [
                  for (final value in HomePeriod.values)
                    AppPeriodOption(
                      value: value,
                      label: value.label(now, locale: l10n.localeName),
                    ),
                ],
                onSelected: (value) =>
                    ref.read(homePeriodProvider.notifier).select(value),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          _SummarySection(state: plan),
          const SizedBox(height: AppSpacing.section),
          AppSectionHeader(
            title: l10n.budgetsTitle,
            actionLabel: l10n.planAddBudget,
            onAction: () => _showAddSheet(context, ref, month),
          ),
          const SizedBox(height: AppSpacing.sm),
          _BudgetsSection(
            month: month,
            budgets: budgets,
            plan: plan,
            onAdd: () => _showAddSheet(context, ref, month),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddSheet(
    BuildContext context,
    WidgetRef ref,
    String month,
  ) async {
    final l10n = AppLocalizations.of(context);
    final settings = await ref.read(settingsProvider.future);
    final currenciesAsync = ref.read(currenciesProvider);
    final categories =
        ref.read(categoriesProvider).value?.where((category) {
          return category.kind.name == 'expense';
        }).toList() ??
        const [];
    final currency = settings.defaultCurrency;
    final digits = digitsFor(currenciesAsync, currency);
    final names = {
      for (final category in categories) category.id: category.name,
    };
    final amountController = TextEditingController(text: '0');
    String? categoryId;
    if (!context.mounted) return;

    final result = await showAppBottomSheet<bool>(
      context,
      builder: (_) => AppBottomSheet(
        title: l10n.budgetNewTitle,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SheetTextField(
              controller: amountController,
              label: l10n.budgetLimitLabel(currency),
              keyboardType: TextInputType.number,
            ),
            const SizedBox(height: AppSpacing.md),
            AppCard(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.md,
                vertical: AppSpacing.sm,
              ),
              radius: AppRadii.medium,
              shadows: const [],
              onTap: () async {
                final picked = await showAppSearchablePicker<String>(
                  context,
                  title: l10n.categoryLabel,
                  options: ['', ...categories.map((item) => item.id)],
                  label: (id) =>
                      id.isEmpty ? l10n.planAllCategories : names[id] ?? id,
                  selected: categoryId ?? '',
                );
                if (picked != null) {
                  categoryId = picked.isEmpty ? null : picked;
                }
              },
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.categoryLabel,
                      style: AppTypography.caption.copyWith(
                        color: context.appColors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 180),
                    child: Text(
                      categoryId == null
                          ? l10n.planAllCategories
                          : names[categoryId] ?? categoryId!,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.end,
                      style: AppTypography.body.copyWith(
                        color: context.appColors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            AppPrimaryButton(
              label: l10n.commonAdd,
              expanded: true,
              icon: Icons.add_rounded,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      ),
    );
    if (result != true || !context.mounted) return;

    late final BigInt amount;
    try {
      amount = parseAmount(
        amountController.text,
        digits,
        locale: l10n.localeName,
      );
    } on AmountParseException catch (error) {
      if (context.mounted) showLocalizedError(context, error, l10n);
      return;
    }
    if (amount <= BigInt.zero) {
      if (context.mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text(l10n.errorAmountPositive)));
      }
      return;
    }
    if (!context.mounted) return;
    final spaceId = await activeSpaceIdOrError(context, ref, l10n);
    if (spaceId == null) return;

    final now = DateTime.now().toUtc();
    try {
      await ref
          .read(budgetRepositoryProvider)
          .upsert(
            Budget(
              id: const IdGenerator().next(),
              spaceId: spaceId,
              categoryId: categoryId,
              periodMonth: month,
              amountMinor: amount,
              currencyCode: currency,
              createdAt: now,
              updatedAt: now,
            ),
          );
    } catch (error) {
      if (context.mounted) showLocalizedError(context, error, l10n);
    }
  }
}

class _SummarySection extends ConsumerWidget {
  const _SummarySection({required this.state});

  final AsyncValue<PlanData> state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;

    return switch (state) {
      AsyncError(:final error) => AppInlineError(
        message: l10n.planSummaryError,
        details: localizedError(error, l10n),
        onRetry: () => ref.invalidate(planDataProvider),
      ),
      AsyncData(:final value) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppSectionHeader(title: l10n.planSummaryTitle),
          const SizedBox(height: AppSpacing.sm),
          AppCard(
            child: Row(
              children: [
                AppCircularProgress(
                  value: value.totals.progress,
                  color: _statusColor(value.totals.status, colors),
                  child: Text(
                    '${(value.totals.progress * 100).round()}%',
                    style: AppTypography.label.copyWith(
                      color: colors.textPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: AppSpacing.md),
                Expanded(
                  child: Column(
                    children: [
                      _MetricRow(
                        label: l10n.planLimit,
                        minor: value.totals.limitMinor,
                        currencyCode: value.totals.currencyCode,
                        digits: value.totals.decimalDigits,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _MetricRow(
                        label: l10n.planSpent,
                        minor: value.totals.spentMinor,
                        currencyCode: value.totals.currencyCode,
                        digits: value.totals.decimalDigits,
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      _MetricRow(
                        label: l10n.planRemaining,
                        minor: value.totals.remainingMinor,
                        currencyCode: value.totals.currencyCode,
                        digits: value.totals.decimalDigits,
                        color: value.totals.remainingMinor.isNegative
                            ? colors.expenseText
                            : colors.textPrimary,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          if (value.totals.unconvertedCount > 0)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.sm),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline_rounded,
                    size: 16,
                    color: colors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      l10n.homeUnconvertedWarning(
                        value.totals.unconvertedCount,
                      ),
                      style: AppTypography.caption.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      _ => AppCard(
        child: Column(
          children: const [
            AppSkeleton(width: 120, height: 14),
            SizedBox(height: AppSpacing.md),
            AppSkeleton(height: 12),
            SizedBox(height: AppSpacing.sm),
            AppSkeleton(height: 12),
          ],
        ),
      ),
    };
  }
}

class _MetricRow extends StatelessWidget {
  const _MetricRow({
    required this.label,
    required this.minor,
    required this.currencyCode,
    required this.digits,
    this.color,
  });

  final String label;
  final BigInt minor;
  final String currencyCode;
  final int digits;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Row(
      children: [
        Text(
          label,
          style: AppTypography.caption.copyWith(color: colors.textSecondary),
        ),
        const Spacer(),
        MoneyAmount(
          minor: minor,
          currencyCode: currencyCode,
          decimalDigits: digits,
          locale: AppLocalizations.of(context).localeName,
          color: color,
        ),
      ],
    );
  }
}

class _BudgetsSection extends ConsumerWidget {
  const _BudgetsSection({
    required this.month,
    required this.budgets,
    required this.plan,
    required this.onAdd,
  });

  final String month;
  final AsyncValue<List<Budget>> budgets;
  final AsyncValue<PlanData> plan;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final currencies = ref.watch(currenciesProvider);

    return switch (budgets) {
      AsyncError(:final error) => AppInlineError(
        message: l10n.planBudgetsError,
        details: localizedError(error, l10n),
        onRetry: () => ref.invalidate(budgetsProvider(month)),
      ),
      AsyncData(:final value) when value.isEmpty => AppEmptyState(
        icon: Icons.savings_outlined,
        title: l10n.planNoBudgets,
        message: l10n.homeYourMoneyInfo,
        actionLabel: l10n.planAddBudget,
        onAction: onAdd,
      ),
      AsyncData() => switch (plan) {
        AsyncData(:final value) => Column(
          children: [
            for (final entry in value.entries) ...[
              _BudgetCard(entry: entry, currencies: currencies),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
        AsyncError(:final error) => AppInlineError(
          message: l10n.planSummaryError,
          details: localizedError(error, l10n),
          onRetry: () => ref.invalidate(planDataProvider),
        ),
        _ => Column(
          children: const [
            _BudgetSkeleton(),
            SizedBox(height: AppSpacing.sm),
            _BudgetSkeleton(),
          ],
        ),
      },
      _ => const Column(children: [_BudgetSkeleton()]),
    };
  }
}

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({required this.entry, required this.currencies});

  final PlanBudgetEntry entry;
  final AsyncValue<List<Currency>> currencies;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final summary = entry.summary;
    final color = _statusColor(entry.status, colors);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppIconContainer(icon: Icons.category_rounded, color: color),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      entry.categoryName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.cardTitle.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                    Text(
                      _statusLabel(entry.status, l10n),
                      style: AppTypography.caption.copyWith(color: color),
                    ),
                  ],
                ),
              ),
              if (summary != null)
                MoneyAmount(
                  minor: summary.budget.amountMinor,
                  currencyCode: summary.budget.currencyCode,
                  decimalDigits: digitsFor(
                    currencies,
                    summary.budget.currencyCode,
                  ),
                  locale: l10n.localeName,
                ),
            ],
          ),
          if (entry.hasConversionGap)
            Padding(
              padding: const EdgeInsets.only(top: AppSpacing.xs),
              child: Text(
                l10n.homeUnconvertedWarning(1),
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.sm),
          Row(
            children: [
              Expanded(
                child: AppProgressBar(
                  value: entry.progress,
                  color: color,
                  trackColor: colors.surfaceMuted,
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              if (summary != null)
                MoneyAmount(
                  minor: summary.spentMinor,
                  currencyCode: summary.budget.currencyCode,
                  decimalDigits: digitsFor(
                    currencies,
                    summary.budget.currencyCode,
                  ),
                  locale: l10n.localeName,
                  color: color,
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BudgetSkeleton extends StatelessWidget {
  const _BudgetSkeleton();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: const [
          AppSkeleton(width: 120, height: 14),
          SizedBox(height: AppSpacing.sm),
          AppSkeleton(height: 8, radius: 4),
        ],
      ),
    );
  }
}

Color _statusColor(BudgetProgressStatus status, AppThemeColors colors) {
  return switch (status) {
    BudgetProgressStatus.normal => colors.primary,
    BudgetProgressStatus.nearLimit => colors.orange,
    BudgetProgressStatus.exceeded => colors.expense,
  };
}

String _statusLabel(BudgetProgressStatus status, AppLocalizations l10n) {
  return switch (status) {
    BudgetProgressStatus.normal => l10n.planStatusNormal,
    BudgetProgressStatus.nearLimit => l10n.planStatusNear,
    BudgetProgressStatus.exceeded => l10n.planStatusExceeded,
  };
}
