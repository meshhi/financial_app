import 'package:finance_app/app/navigation/back_navigation.dart';
import 'package:finance_app/design_system/design_system.dart';
import 'package:finance_app/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/di.dart';
import '../../../shared/localization/error_labels.dart';
import '../domain/export_service.dart';

class ExportScreen extends ConsumerStatefulWidget {
  const ExportScreen({super.key});

  @override
  ConsumerState<ExportScreen> createState() => _ExportScreenState();
}

class _ExportScreenState extends ConsumerState<ExportScreen> {
  ExportResult? _result;
  bool _loading = false;
  bool _showJson = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final result = _result;
    return AppScaffold(
      appBar: AppBar(
        leading: navigationBackLeading(context),
        title: Text(l10n.exportTitle),
        actions: [
          if (result != null)
            AppIconButton(
              icon: _showJson ? Icons.table_chart_rounded : Icons.code_rounded,
              tooltip: _showJson
                  ? l10n.exportShowCsvTooltip
                  : l10n.exportShowJsonTooltip,
              onPressed: () => setState(() => _showJson = !_showJson),
            ),
        ],
      ),
      body: AppConstrainedListView(
        children: [
          Text(
            l10n.exportDescription,
            style: AppTypography.body.copyWith(
              color: context.appColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          AppPrimaryButton(
            label: _loading ? l10n.exportPreparing : l10n.exportPrepareButton,
            icon: Icons.file_download_outlined,
            expanded: true,
            isLoading: _loading,
            onPressed: _build,
          ),
          if (_error != null) ...[
            const SizedBox(height: AppSpacing.sm),
            AppInlineError(
              message: l10n.exportError(_error!),
              compact: true,
              onRetry: _build,
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: AppSpacing.section),
            AppCard(
              child: SelectableText(
                _showJson ? result.json : result.csv,
                style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Future<void> _build() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await ref.read(exportServiceProvider).build();
      if (mounted) {
        setState(() => _result = result);
      }
    } catch (error) {
      if (mounted) {
        setState(() {
          _error = localizedError(error, l10n);
        });
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}
