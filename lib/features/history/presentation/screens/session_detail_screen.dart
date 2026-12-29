import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/notes/presentation/notes_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/shared/widgets/status_badge.dart';

class SessionDetailScreen extends ConsumerWidget {
  const SessionDetailScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sessionAsync = ref.watch(sessionByIdProvider(sessionId));

    return Scaffold(
      appBar: AppBar(
        title: const Text('Session Details'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Edit session',
            icon: const Icon(LucideIcons.pencil),
            onPressed: () => context.push('/history/$sessionId/edit'),
          ),
        ],
      ),
      body: sessionAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Could not load session.')),
        data: (session) {
          if (session == null) {
            return const Center(child: Text('Session not found.'));
          }
          final noteAsync = session.noteId == null
              ? null
              : ref.watch(noteByIdProvider(session.noteId!));

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
            children: <Widget>[
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Icon(
                          LucideIcons.flame,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            session.sessionType.label,
                            style: theme.textTheme.titleLarge,
                          ),
                        ),
                        StatusBadge(status: session.status),
                      ],
                    ),
                    const SizedBox(height: 20),
                    Text(
                      DurationUtilsX.clock(session.completedDuration),
                      style: theme.textTheme.displayLarge?.copyWith(
                        fontSize: 42,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${session.completionPercentage.toStringAsFixed(0)}% of '
                      '${DurationUtilsX.compact(session.plannedDuration)} planned',
                      style: theme.textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: LinearProgressIndicator(
                        value: (session.completionPercentage / 100).clamp(
                          0.0,
                          1.0,
                        ),
                        minHeight: 7,
                        backgroundColor: AppPalette.of(context).border,
                        valueColor: AlwaysStoppedAnimation<Color>(
                          theme.colorScheme.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text('Details', style: theme.textTheme.titleMedium),
                    const SizedBox(height: 12),
                    _Row(
                      'Date',
                      DateUtilsX.formatShortDate(session.localStart!),
                    ),
                    _Row('Started', DateUtilsX.formatTime(session.localStart!)),
                    _Row(
                      'Ended',
                      session.localEnd == null
                          ? '—'
                          : DateUtilsX.formatTime(session.localEnd!),
                    ),
                    _Row(
                      'Credited focus',
                      DurationUtilsX.compact(session.completedDuration),
                    ),
                    _Row(
                      'Planned',
                      DurationUtilsX.compact(session.plannedDuration),
                    ),
                    _Row(
                      'Manually adjusted',
                      session.manuallyAdjusted ? 'Yes' : 'No',
                    ),
                  ],
                ),
              ),
              if (noteAsync != null) ...<Widget>[
                const SizedBox(height: 16),
                noteAsync.when(
                  loading: () => const SizedBox.shrink(),
                  error: (_, _) => const SizedBox.shrink(),
                  data: (note) {
                    if (note == null) return const SizedBox.shrink();
                    return AppCard(
                      onTap: () => context.push('/notes/${note.id}/edit'),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Icon(
                                LucideIcons.stickyNote,
                                size: 18,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'Session note',
                                  style: theme.textTheme.titleSmall,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(note.title, style: theme.textTheme.titleMedium),
                          if (note.excerpt.isNotEmpty) ...<Widget>[
                            const SizedBox(height: 6),
                            Text(
                              note.excerpt,
                              style: theme.textTheme.bodyMedium,
                            ),
                          ],
                        ],
                      ),
                    );
                  },
                ),
              ],
              const SizedBox(height: 24),
              Row(
                children: <Widget>[
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () => context.push('/history/$sessionId/edit'),
                      icon: const Icon(LucideIcons.pencil, size: 17),
                      label: const Text('Edit'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirmed = await showConfirmDialog(
                          context,
                          title: 'Delete session?',
                          message: 'This cannot be undone. Daily statistics will be recalculated.',
                        );
                        if (confirmed && context.mounted) {
                          await ref
                              .read(sessionHistoryProvider.notifier)
                              .delete(session.id);
                          if (context.mounted) context.pop();
                        }
                      },
                      icon: Icon(
                        LucideIcons.trash2,
                        size: 17,
                        color: AppPalette.of(context).error,
                      ),
                      label: Text(
                        'Delete',
                        style: TextStyle(color: AppPalette.of(context).error),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: LayoutBuilder(
        builder: (context, constraints) => Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 12),
            ConstrainedBox(
              constraints: BoxConstraints(maxWidth: constraints.maxWidth * 0.5),
              child: Text(
                value,
                textAlign: TextAlign.end,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
