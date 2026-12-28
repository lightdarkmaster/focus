import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/features/analytics/presentation/analytics_providers.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/notes/presentation/notes_providers.dart';
import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/shared/widgets/settings_tile.dart';

class DataManagementScreen extends ConsumerStatefulWidget {
  const DataManagementScreen({super.key});

  @override
  ConsumerState<DataManagementScreen> createState() =>
      _DataManagementScreenState();
}

class _DataManagementScreenState extends ConsumerState<DataManagementScreen> {
  bool _busy = false;
  final TextEditingController _pasteController = TextEditingController();

  @override
  void dispose() {
    _pasteController.dispose();
    super.dispose();
  }

  Future<void> _export(String content, String extension) async {
    setState(() => _busy = true);
    try {
      final dir = await getApplicationDocumentsDirectory();
      final stamp = DateTime.now()
          .toIso8601String()
          .replaceAll(':', '-')
          .substring(0, 19);
      final file = File('${dir.path}/candle_focus_$stamp.$extension');
      await file.writeAsString(content);
      await SharePlus.instance.share(
        ShareParams(files: <XFile>[XFile(file.path)]),
      );
      if (mounted) {
        showAppSnackBar(context, 'Saved to ${file.path}');
      }
    } catch (error) {
      if (mounted) {
        showAppSnackBar(context, 'Export failed: $error', isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _pickAndImport() async {
    try {
      final picked = await FilePicker.pickFiles(
        type: FileType.custom,
        allowedExtensions: <String>['json'],
      );
      if (picked.isEmpty) return;
      final content = utf8.decode(await picked.first.readAsBytes());
      await _import(content);
    } catch (error) {
      if (mounted) {
        showAppSnackBar(context, 'Could not read file: $error', isError: true);
      }
    }
  }

  Future<void> _import(String content) async {
    final replace = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Import backup'),
        content: const Text(
          'Merge with existing data, or replace matching records with the '
          'backup version?',
        ),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Merge'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Replace'),
          ),
        ],
      ),
    );
    if (replace == null) return;
    setState(() => _busy = true);
    try {
      final result = await ref
          .read(exportServiceProvider)
          .importJson(content, replaceExisting: replace);
      await _refreshAll();
      if (mounted) {
        showAppSnackBar(
          context,
          'Imported ${result.sessions} sessions, ${result.notes} notes '
          'and ${result.presets} presets',
        );
      }
    } catch (error) {
      if (mounted) {
        showAppSnackBar(context, 'Import failed: $error', isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _clearAll() async {
    final confirmed = await showConfirmDialog(
      context,
      title: 'Clear all data?',
      message:
          'All notes, sessions, presets and settings will be permanently '
          'deleted from this device. Export a backup first if you want to '
          'keep a copy.',
      confirmLabel: 'Clear everything',
    );
    if (!confirmed) return;
    setState(() => _busy = true);
    try {
      await ref.read(notificationServiceProvider).cancelAll();
      await ref.read(appDatabaseProvider).clearUserData(includeSettings: true);
      await _refreshAll();
      if (mounted) {
        showAppSnackBar(context, 'All local data has been cleared');
      }
    } catch (error) {
      if (mounted) {
        showAppSnackBar(context, 'Could not clear data: $error', isError: true);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _refreshAll() async {
    await ref.read(appSettingsProvider.notifier).load();
    await Future.wait<void>(<Future<void>>[
      ref.read(sessionHistoryProvider.notifier).load(),
      ref.read(notesNotifierProvider.notifier).load(),
      ref.read(presetsNotifierProvider.notifier).load(),
      ref.read(timerControllerProvider.notifier).refresh(),
    ]);
    ref.invalidate(allSessionsProvider);
    ref.invalidate(dailyTotalsProvider);
    ref.invalidate(productivityStatsProvider);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final exportService = ref.read(exportServiceProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Data & Backup')),
      body: _busy
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: <Widget>[
                Text(
                  'Candle Focus works entirely offline. Your data lives in a '
                  'local SQLite database. Export a JSON backup before clearing '
                  'data or switching devices.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 18),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      SettingsTile(
                        icon: LucideIcons.download,
                        title: 'Export full backup (JSON)',
                        subtitle: 'Notes, sessions, presets and settings',
                        onTap: () async =>
                            _export(await exportService.exportJson(), 'json'),
                      ),
                      SettingsTile(
                        icon: LucideIcons.fileSpreadsheet,
                        title: 'Export notes (CSV)',
                        subtitle: 'Spreadsheet-friendly notes',
                        onTap: () async => _export(
                          await exportService.exportNotesCsv(),
                          'csv',
                        ),
                      ),
                      SettingsTile(
                        icon: LucideIcons.table2,
                        title: 'Export history (CSV)',
                        subtitle: 'All timed sessions',
                        onTap: () async => _export(
                          await exportService.exportSessionsCsv(),
                          'csv',
                        ),
                        isLast: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: <Widget>[
                      SettingsTile(
                        icon: LucideIcons.upload,
                        title: 'Import backup file',
                        subtitle: 'Choose a Candle Focus .json backup',
                        onTap: _pickAndImport,
                      ),
                      ExpansionTile(
                        leading: Icon(
                          LucideIcons.clipboardPaste,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(
                          'Paste backup JSON',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            fontSize: 15,
                          ),
                        ),
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                            child: Column(
                              children: <Widget>[
                                TextField(
                                  controller: _pasteController,
                                  maxLines: 6,
                                  decoration: const InputDecoration(
                                    hintText: 'Paste JSON backup here',
                                    border: OutlineInputBorder(),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                Align(
                                  alignment: Alignment.centerRight,
                                  child: FilledButton(
                                    onPressed: () =>
                                        _import(_pasteController.text),
                                    child: const Text('Validate & import'),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  padding: EdgeInsets.zero,
                  child: SettingsTile(
                    icon: LucideIcons.trash2,
                    title: 'Clear all local data',
                    subtitle: 'Permanently remove notes, history and settings',
                    trailing: Icon(
                      LucideIcons.chevronRight,
                      size: 18,
                      color: AppPalette.of(context).error,
                    ),
                    onTap: _clearAll,
                    isLast: true,
                  ),
                ),
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    'App version ${AppConstants.appVersion} · Offline storage',
                    style: theme.textTheme.labelSmall,
                  ),
                ),
              ],
            ),
    );
  }
}
