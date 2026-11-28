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
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.exportTitle),
        actions: [
          if (result != null)
            IconButton(
              tooltip: _showJson
                  ? l10n.exportShowCsvTooltip
                  : l10n.exportShowJsonTooltip,
              onPressed: () => setState(() => _showJson = !_showJson),
              icon: Icon(_showJson ? Icons.table_chart : Icons.code),
            ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(l10n.exportDescription),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: _loading ? null : _build,
              icon: const Icon(Icons.file_download_outlined),
              label: Text(
                _loading ? l10n.exportPreparing : l10n.exportPrepareButton,
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            if (result != null) ...[
              const SizedBox(height: 16),
              Expanded(
                child: SelectableText(
                  _showJson ? result.json : result.csv,
                  style: const TextStyle(fontFamily: 'monospace', fontSize: 12),
                ),
              ),
            ],
          ],
        ),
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
        setState(() => _error = l10n.exportError(localizedError(error, l10n)));
      }
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }
}
