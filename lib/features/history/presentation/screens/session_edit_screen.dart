import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';

/// Allows manual correction of historical records. Changes are flagged with
/// `manually_adjusted` and trigger daily statistics recalculation.
class SessionEditScreen extends ConsumerStatefulWidget {
  const SessionEditScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  ConsumerState<SessionEditScreen> createState() => _SessionEditScreenState();
}

class _SessionEditScreenState extends ConsumerState<SessionEditScreen> {
  SessionType _type = SessionType.focus;
  SessionStatus _status = SessionStatus.completed;
  int _plannedMinutes = 25;
  int _completedMinutes = 25;
  bool _saving = false;
  bool _loaded = false;
  TimerSession? _original;

  @override
  void initState() {
    super.initState();
    final existing = ref
        .read(sessionHistoryProvider)
        .sessions
        .where((s) => s.id == widget.sessionId)
        .firstOrNull;
    if (existing != null) {
      _original = existing;
      _type = existing.sessionType;
      _status = existing.status;
      _plannedMinutes = (existing.plannedDuration / 60).round();
      _completedMinutes = (existing.completedDuration / 60).round();
      _loaded = true;
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final session = await ref.read(
          sessionByIdProvider(widget.sessionId).future,
        );
        if (session == null || !mounted) {
          if (mounted) context.pop();
          return;
        }
        setState(() {
          _original = session;
          _type = session.sessionType;
          _status = session.status;
          _plannedMinutes = (session.plannedDuration / 60).round();
          _completedMinutes = (session.completedDuration / 60).round();
          _loaded = true;
        });
      });
    }
  }

  Future<void> _save() async {
    final original = _original;
    if (original == null || _saving) return;
    setState(() => _saving = true);
    // Keep the exact seconds unless the slider was actually moved.
    int seconds(int minutes, int exact) =>
        minutes == (exact / 60).round() ? exact : minutes * 60;
    final completedSeconds = seconds(
      _completedMinutes,
      original.completedDuration,
    );
    final end =
        _status == SessionStatus.completed ||
            _status == SessionStatus.interrupted
        ? original.start.add(Duration(seconds: completedSeconds))
        : original.end;
    final updated = original.copyWith(
      sessionType: _type,
      status: _status,
      plannedDuration: seconds(_plannedMinutes, original.plannedDuration),
      actualDuration: completedSeconds,
      completedDuration: completedSeconds,
      end: end,
      manuallyAdjusted: true,
    );
    try {
      await ref.read(sessionHistoryProvider.notifier).updateSession(updated);
      if (mounted) {
        showAppSnackBar(context, 'Session updated');
        context.pop();
      }
    } catch (error) {
      if (!mounted) return;
      setState(() => _saving = false);
      showAppSnackBar(context, 'Could not update: $error', isError: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Session')),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
              children: <Widget>[
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Session type', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children: SessionType.values.map((type) {
                          return ChoiceChip(
                            label: Text(type.shortLabel),
                            selected: _type == type,
                            onSelected: (_) => setState(() => _type = type),
                          );
                        }).toList(),
                      ),
                      const SizedBox(height: 22),
                      Text('Status', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 10),
                      Wrap(
                        spacing: 8,
                        children:
                            <SessionStatus>[
                              SessionStatus.completed,
                              SessionStatus.interrupted,
                              SessionStatus.cancelled,
                            ].map((status) {
                              return ChoiceChip(
                                label: Text(status.label),
                                selected: _status == status,
                                onSelected: (_) =>
                                    setState(() => _status = status),
                              );
                            }).toList(),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text('Durations', style: theme.textTheme.titleSmall),
                      const SizedBox(height: 12),
                      _SliderRow(
                        label: 'Planned',
                        minutes: _plannedMinutes,
                        onChange: (v) => setState(() => _plannedMinutes = v),
                      ),
                      _SliderRow(
                        label: 'Credited',
                        minutes: _completedMinutes,
                        onChange: (v) => setState(() => _completedMinutes = v),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Only completed and interrupted sessions contribute to '
                        'focus totals and streaks. Edits are marked as manual.',
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                FilledButton(
                  onPressed: _saving ? null : _save,
                  child: _saving
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Save changes'),
                ),
              ],
            ),
    );
  }
}

class _SliderRow extends StatelessWidget {
  const _SliderRow({
    required this.label,
    required this.minutes,
    required this.onChange,
  });

  final String label;
  final int minutes;
  final ValueChanged<int> onChange;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(
              child: Text(
                label,
                style: theme.textTheme.bodyMedium,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '$minutes min',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: minutes.toDouble(),
          min: 0,
          max: math.max(180, minutes).toDouble(),
          divisions: math.max(180, minutes),
          onChanged: (v) => onChange(v.round()),
        ),
      ],
    );
  }
}
