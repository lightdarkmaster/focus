import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/notes/presentation/notes_providers.dart';
import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/features/timer/widgets/candle_timer_widget.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';

/// Dedicated full-screen timer experience.
class TimerScreen extends ConsumerWidget {
  const TimerScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final timer = ref.watch(timerControllerProvider);
    final presets = ref.watch(presetsListProvider);
    final preset = presets
        .where((p) => p.id == (timer.active?.presetId ?? settings.defaultPresetId))
        .firstOrNull;
    final totals = ref.watch(dailyTotalsProvider).value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Presets',
            icon: const Icon(LucideIcons.slidersHorizontal),
            onPressed: () => context.push('/presets'),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
          children: <Widget>[
            Center(
              child: Text(
                preset?.name ?? 'Free focus',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.primary,
                ),
              ),
            ),
            const SizedBox(height: 16),
            const CandleTimerWidget(expanded: true),
            const SizedBox(height: 28),
            AppCard(
              child: Row(
                children: <Widget>[
                  Icon(LucideIcons.flame, color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Today', style: theme.textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          '${DurationUtilsX.compact(totals?.today ?? 0)} focused · '
                          '${totals?.todayCompleted ?? 0} completed sessions',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  TextButton(
                    onPressed: () => context.push('/analytics'),
                    child: const Text('Insights'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
            AppCard(
              onTap: () => context.push('/notes/new'),
              child: Row(
                children: <Widget>[
                  Icon(LucideIcons.stickyNote,
                      color: theme.colorScheme.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text('Capture a thought',
                            style: theme.textTheme.titleSmall),
                        const SizedBox(height: 2),
                        Text(
                          timer.active != null
                              ? 'Attach a note to this session'
                              : 'Jot down ideas before you begin',
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const Icon(LucideIcons.plus, size: 18),
                ],
              ),
            ),
            if (timer.active != null) ...<Widget>[
              const SizedBox(height: 14),
              _SessionNotes(sessionId: timer.active!.sessionId),
            ],
          ],
        ),
      ),
    );
  }
}

class _SessionNotes extends ConsumerWidget {
  const _SessionNotes({required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notesAsync = ref.watch(sessionNotesProvider(sessionId));
    final theme = Theme.of(context);
    return notesAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (_, _) => const SizedBox.shrink(),
      data: (notes) {
        if (notes.isEmpty) return const SizedBox.shrink();
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text('Notes for this session', style: theme.textTheme.titleSmall),
              const SizedBox(height: 10),
              ...notes.map((Note note) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: InkWell(
                      onTap: () => context.push('/notes/${note.id}/edit'),
                      child: Text('• ${note.title}',
                          style: theme.textTheme.bodyMedium),
                    ),
                  )),
            ],
          ),
        );
      },
    );
  }
}

