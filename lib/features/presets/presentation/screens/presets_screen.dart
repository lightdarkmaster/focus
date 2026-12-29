import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/shared/widgets/empty_state.dart';

class PresetsScreen extends ConsumerWidget {
  const PresetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final state = ref.watch(presetsNotifierProvider);
    final settings = ref.watch(appSettingsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Timer Presets')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/presets/new'),
        tooltip: 'New preset',
        child: const Icon(LucideIcons.plus),
      ),
      body: state.loading
          ? const Center(child: CircularProgressIndicator())
          : state.presets.isEmpty
          ? EmptyState(
              icon: LucideIcons.slidersHorizontal,
              title: 'No presets yet',
              message: 'Create a timer preset tailored to your rhythm.',
              actionLabel: 'New preset',
              onAction: () => context.push('/presets/new'),
            )
          : RefreshIndicator(
              onRefresh: ref.read(presetsNotifierProvider.notifier).load,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 96),
                children: <Widget>[
                  Text(
                    'Choose a rhythm for your candle. Changing the default '
                    'updates your timer durations immediately.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 18),
                  ...state.presets.map((preset) {
                    final isDefault = preset.id == settings.defaultPresetId;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: AppCard(
                        borderColor: isDefault
                            ? theme.colorScheme.primary
                            : null,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                Icon(
                                  isDefault
                                      ? LucideIcons.flame
                                      : LucideIcons.timer,
                                  size: 19,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    preset.name,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                ),
                                if (isDefault)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: theme.colorScheme.primary
                                          .withValues(alpha: 0.14),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      'Default',
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: theme.colorScheme.primary,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            Row(
                              children: <Widget>[
                                _Metric('Focus', '${preset.focusDuration}m'),
                                _Metric(
                                  'Short',
                                  '${preset.shortBreakDuration}m',
                                ),
                                _Metric('Long', '${preset.longBreakDuration}m'),
                                _Metric(
                                  'Cycle',
                                  '${preset.longBreakInterval} sessions',
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              alignment: WrapAlignment.spaceBetween,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              spacing: 4,
                              runSpacing: 4,
                              children: <Widget>[
                                if (!isDefault)
                                  FilledButton.tonal(
                                    onPressed: () async {
                                      await ref
                                          .read(
                                            presetsNotifierProvider.notifier,
                                          )
                                          .setDefault(preset.id);
                                      if (context.mounted) {
                                        showAppSnackBar(
                                          context,
                                          '${preset.name} is now your default',
                                        );
                                      }
                                    },
                                    child: const Text('Use preset'),
                                  )
                                else
                                  Text(
                                    'Active',
                                    style: theme.textTheme.labelMedium
                                        ?.copyWith(
                                          color: theme.colorScheme.primary,
                                        ),
                                  ),
                                if (!preset.isSystem) ...<Widget>[
                                  IconButton(
                                    tooltip: 'Edit',
                                    icon: const Icon(
                                      LucideIcons.pencil,
                                      size: 18,
                                    ),
                                    onPressed: () => context.push(
                                      '/presets/${preset.id}/edit',
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Delete',
                                    icon: const Icon(
                                      LucideIcons.trash2,
                                      size: 18,
                                    ),
                                    onPressed: () async {
                                      final confirmed = await showConfirmDialog(
                                        context,
                                        title: 'Delete preset?',
                                        message:
                                            '“${preset.name}” will be removed. '
                                            'Completed sessions are unaffected.',
                                      );
                                      if (confirmed) {
                                        await ref
                                            .read(
                                              presetsNotifierProvider.notifier,
                                            )
                                            .delete(preset.id);
                                      }
                                    },
                                  ),
                                ],
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ],
              ),
            ),
    );
  }
}

class _Metric extends StatelessWidget {
  const _Metric(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(label, style: theme.textTheme.labelSmall),
          const SizedBox(height: 3),
          Text(value, style: theme.textTheme.titleSmall),
        ],
      ),
    );
  }
}
