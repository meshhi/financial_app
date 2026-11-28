import 'dart:convert';

import '../../../core/domain/posting_effect.dart';
import '../../accounts/domain/account.dart';
import '../../accounts/domain/account_repository.dart';
import '../../budgets/domain/budget.dart';
import '../../budgets/domain/budget_repository.dart';
import '../../categories/domain/category.dart';
import '../../categories/domain/category_repository.dart';
import '../../currencies/domain/currency.dart';
import '../../currencies/domain/currency_repository.dart';
import '../../recurring/domain/recurring_repository.dart';
import '../../recurring/domain/recurring_rule.dart';
import '../../transactions/domain/transaction_record.dart';
import '../../transactions/domain/transaction_repository.dart';

class ExportResult {
  final String csv;
  final String json;

  const ExportResult(this.csv, this.json);
}

class ExportService {
  const ExportService(
    this._accounts,
    this._categories,
    this._transactions,
    this._budgets,
    this._rules,
    this._currencies,
  );

  final AccountRepository _accounts;
  final CategoryRepository _categories;
  final TransactionRepository _transactions;
  final BudgetRepository _budgets;
  final RecurringRepository _rules;
  final CurrencyRepository _currencies;

  Future<ExportResult> build() async {
    final accounts = await _accounts.getAll();
    final categories = await _categories.getAll();
    final transactions = await _transactions.getAll();
    final budgets = await _budgets.getAll();
    final rules = await _rules.getAll();
    final currencies = await _currencies.getAll();

    final buffer = StringBuffer()
      ..writeln('section,id,name_or_kind,field_3,field_4,field_5,field_6');
    _writeSection(buffer, 'account', accounts.map(_accountCsv));
    _writeSection(buffer, 'category', categories.map(_categoryCsv));
    _writeSection(buffer, 'transaction', transactions.map(_transactionCsv));
    _writeSection(buffer, 'budget', budgets.map(_budgetCsv));
    _writeSection(buffer, 'recurring_rule', rules.map(_ruleCsv));
    _writeSection(buffer, 'currency', currencies.map(_currencyCsv));

    final json = jsonEncode({
      'accounts': accounts
          .map(
            (a) => {
              'id': a.id,
              'spaceId': a.spaceId,
              'name': a.name,
              'type': a.type.name,
              'currencyCode': a.currencyCode,
              'initialBalanceMinor': a.initialBalanceMinor.toString(),
              'note': a.note,
              'isArchived': a.isArchived,
            },
          )
          .toList(),
      'categories': categories
          .map(
            (c) => {
              'id': c.id,
              'spaceId': c.spaceId,
              'name': c.name,
              'kind': c.kind.name,
            },
          )
          .toList(),
      'transactions': transactions
          .map(
            (t) => {
              'id': t.id,
              'spaceId': t.spaceId,
              'kind': t.kind.name,
              'categoryId': t.categoryId,
              'note': t.note,
              'occurredAt': t.occurredAt.toIso8601String(),
              'sourceCurrencyCode': t.sourceCurrencyCode,
              'rateValue': t.rateValue?.toString(),
              'rateScale': t.rateScale,
              'postings': t.postings
                  .map(
                    (p) => {
                      'id': p.id,
                      'accountId': p.accountId,
                      'amountMinor': p.amountMinor.toString(),
                      'effect': p.effect.value,
                      'currencyCode': p.currencyCode,
                    },
                  )
                  .toList(),
            },
          )
          .toList(),
      'budgets': budgets
          .map(
            (b) => {
              'id': b.id,
              'spaceId': b.spaceId,
              'categoryId': b.categoryId,
              'periodMonth': b.periodMonth,
              'amountMinor': b.amountMinor.toString(),
              'currencyCode': b.currencyCode,
            },
          )
          .toList(),
      'recurringRules': rules
          .map(
            (r) => {
              'id': r.id,
              'spaceId': r.spaceId,
              'kind': r.kind.name,
              'accountId': r.targetAccountId,
              'amountMinor': r.amountMinor.toString(),
              'currencyCode': r.currencyCode,
              'intervalCount': r.intervalCount,
              'intervalUnit': r.intervalUnit.name,
              'nextRunAt': r.nextRunAt.toIso8601String(),
              'isActive': r.isActive,
            },
          )
          .toList(),
    });

    return ExportResult(buffer.toString(), json);
  }

  void _writeSection(
    StringBuffer buffer,
    String section,
    Iterable<String> rows,
  ) {
    for (final row in rows) {
      buffer.writeln('$section,$row');
    }
  }

  String _accountCsv(Account a) =>
      '${_escape(a.id)},${_escape(a.name)},${a.type.name},${a.initialBalanceMinor},${a.currencyCode}';
  String _categoryCsv(Category c) =>
      '${_escape(c.id)},${_escape(c.name)},${c.kind.name},,';
  String _transactionCsv(TransactionRecord t) =>
      '${_escape(t.id)},${t.kind.name},,${t.occurredAt.toIso8601String()},${_escape(t.note ?? '')}';
  String _budgetCsv(Budget b) =>
      '${_escape(b.id)},${b.periodMonth},${b.amountMinor},${b.currencyCode},,';
  String _ruleCsv(RecurringRule r) =>
      '${_escape(r.id)},${r.kind.name},${r.amountMinor},${r.currencyCode},${r.nextRunAt.toIso8601String()}';
  String _currencyCsv(Currency c) =>
      '${c.code},${_escape(c.name)},${c.symbol},${c.decimalDigits},';

  String _escape(String value) => '"${value.replaceAll('"', '""')}"';
}
