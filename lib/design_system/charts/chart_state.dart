import 'package:flutter/foundation.dart';

import 'chart_models.dart';

/// Состояние графика. Выбирает экран, набор его не угадывает.
sealed class ChartState {
  const ChartState();

  const factory ChartState.data(ChartData data, {String? warning}) =
      ChartDataState;

  const factory ChartState.loading() = ChartLoadingState;

  const factory ChartState.empty({String? title, String? message}) =
      ChartEmptyState;

  const factory ChartState.error({
    String? message,
    String? details,
    VoidCallback? onRetry,
  }) = ChartErrorState;

  const factory ChartState.disabled(ChartData data, {String? warning}) =
      ChartDisabledState;

  const factory ChartState.notApplicable({String? title, String? message}) =
      ChartNotApplicableState;
}

/// Данные есть, график интерактивен.
final class ChartDataState extends ChartState {
  const ChartDataState(this.data, {this.warning});

  final ChartData data;

  /// Предупреждение экрана, например о неполной конвертации.
  final String? warning;
}

/// Данные загружаются.
final class ChartLoadingState extends ChartState {
  const ChartLoadingState();
}

/// Данных нет: экран сам решил заменить график пустым состоянием.
final class ChartEmptyState extends ChartState {
  const ChartEmptyState({this.title, this.message});

  final String? title;
  final String? message;
}

/// Ошибка загрузки или нарушение контракта данных.
final class ChartErrorState extends ChartState {
  const ChartErrorState({this.message, this.details, this.onRetry});

  final String? message;

  final String? details;
  final VoidCallback? onRetry;
}

/// Данные есть, но взаимодействие выключено.
final class ChartDisabledState extends ChartState {
  const ChartDisabledState(this.data, {this.warning});

  final ChartData data;
  final String? warning;
}

/// График неприменим: вместо осей выводится заглушка.
final class ChartNotApplicableState extends ChartState {
  const ChartNotApplicableState({this.title, this.message});

  final String? title;
  final String? message;
}
