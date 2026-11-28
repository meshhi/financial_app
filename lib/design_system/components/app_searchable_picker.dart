import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';
import 'app_bottom_sheet.dart';
import 'app_buttons.dart';
import 'app_divider.dart';

/// Выбор значения из списка с поиском в нижней панели.
///
/// Возвращает `null`, если пользователь закрыл панель без выбора.
Future<T?> showAppSearchablePicker<T>(
  BuildContext context, {
  required String title,
  required List<T> options,
  required String Function(T) label,
  T? selected,
  String? searchHint,
}) {
  return showAppBottomSheet<T>(
    context,
    builder: (_) => _AppSearchablePicker<T>(
      title: title,
      options: options,
      label: label,
      selected: selected,
      searchHint: searchHint,
    ),
  );
}

class _AppSearchablePicker<T> extends StatefulWidget {
  const _AppSearchablePicker({
    required this.title,
    required this.options,
    required this.label,
    this.selected,
    this.searchHint,
  });

  final String title;
  final List<T> options;
  final String Function(T) label;
  final T? selected;
  final String? searchHint;

  @override
  State<_AppSearchablePicker<T>> createState() =>
      _AppSearchablePickerState<T>();
}

class _AppSearchablePickerState<T> extends State<_AppSearchablePicker<T>> {
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.appColors;
    final query = _searchController.text.trim().toLowerCase();
    final visible = widget.options
        .where((option) => widget.label(option).toLowerCase().contains(query))
        .toList();

    return AppBottomSheet(
      title: widget.title,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(
            controller: _searchController,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(
              prefixIcon: const Icon(Icons.search_rounded),
              hintText: widget.searchHint ?? l10n.commonSearch,
              border: const OutlineInputBorder(borderRadius: appControlRadius),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          if (visible.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
              child: Text(
                l10n.commonSearchEmpty,
                textAlign: TextAlign.center,
                style: AppTypography.caption.copyWith(
                  color: colors.textSecondary,
                ),
              ),
            )
          else
            for (var index = 0; index < visible.length; index++) ...[
              if (index > 0) const AppDivider(indent: AppSpacing.lg),
              _PickerOption<T>(
                label: widget.label(visible[index]),
                selected: visible[index] == widget.selected,
                onTap: () => Navigator.of(context).pop(visible[index]),
              ),
            ],
        ],
      ),
    );
  }
}

class _PickerOption<T> extends StatelessWidget {
  const _PickerOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return InkWell(
      onTap: onTap,
      borderRadius: appControlRadius,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.sm,
          vertical: AppSpacing.md,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.body.copyWith(
                  color: selected ? colors.primaryDeep : colors.textPrimary,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ),
            if (selected)
              Icon(Icons.check_rounded, size: 20, color: colors.primaryDeep),
          ],
        ),
      ),
    );
  }
}
