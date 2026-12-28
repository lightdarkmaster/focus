import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_typography.dart';
import 'package:focus/core/utils/date_utils.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/features/timer/widgets/realistic_candle_timer.dart';

/// Shown immediately after a session completes.
class CompletionScreen extends ConsumerWidget {
  const CompletionScreen({super.key, required this.sessionId});

  final String sessionId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final sessionAsync = ref.watch(sessionByIdProvider(sessionId));
    final settings = ref.watch(appSettingsProvider);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (_, _) => _done(ref, context),
      child: Scaffold(
        body: SafeArea(
          child: sessionAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  const Text('Could not load this session.'),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () => _done(ref, context),
                    child: const Text('Back to Home'),
                  ),
                ],
              ),
            ),
            data: (session) {
              if (session == null) {
                return Center(
                  child: FilledButton(
                    onPressed: () => _done(ref, context),
                    child: const Text('Back to Home'),
                  ),
                );
              }
              final wasFocus = session.sessionType.isFocus;
              final localStart = session.localStart;
              // Match the timer controller's cycle logic so manual and
              // auto-start always agree on the next stage.
              final nextType = ref
                  .read(timerControllerProvider.notifier)
                  .nextSessionType(session.sessionType);

              return ListView(
                padding: const EdgeInsets.symmetric(
                    horizontal: 24, vertical: 24),
                children: <Widget>[
                  const SizedBox(height: 24),
                  Center(
                    child: Container(
                      width: 260,
                      height: 320,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: <Color>[
                            theme.colorScheme.primary.withValues(alpha: 0.18),
                            theme.colorScheme.primary.withValues(alpha: 0.02),
                            Colors.transparent,
                          ],
                          stops: const <double>[0.0, 0.55, 1.0],
                        ),
                      ),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween<double>(begin: 0.92, end: 1.0),
                        duration: const Duration(milliseconds: 700),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, child) => Opacity(opacity: value, child: Transform.scale(scale: value, child: child)),
                        child: RealisticCandleTimer(
                          remainingDuration: Duration.zero,
                          totalDuration: Duration(seconds: session.plannedDuration <= 0 ? 1 : session.plannedDuration),
                          isRunning: false,
                          isPaused: false,
                          themeStyle: settings.candleTheme,
                          flameStyle: settings.candleAnimation,
                          sessionType: session.sessionType,
                          size: 220,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text(
                    wasFocus ? 'Beautifully done' : 'Refreshed and ready',
                    style: theme.textTheme.displayMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    wasFocus
                        ? 'You kept your attention on what matters.'
                        : 'A pause is part of the practice.',
                    style: theme.textTheme.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  AppCard(
                    child: Column(
                      children: <Widget>[
                        Text(
                          DurationUtilsX.clock(session.completedDuration),
                          style: AppTypography.timerDigits(
                            theme.colorScheme.primary,
                            size: 48,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          localStart == null
                              ? session.sessionType.shortLabel
                              : '${session.sessionType.shortLabel} · '
                                  '${DateUtilsX.formatShortDate(localStart)} · '
                                  '${DateUtilsX.formatTime(localStart)}',
                          style: theme.textTheme.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),
                  FilledButton.icon(
                    onPressed: () async {
                      final timer = ref.read(timerControllerProvider.notifier);
                      await _done(ref, context);
                      await timer.start(type: nextType);
                    },
                    icon: Icon(
                        nextType.isFocus ? LucideIcons.flame : LucideIcons.coffee),
                    label: Text(
                      nextType.isFocus
                          ? 'Start next focus'
                          : 'Start ${nextType.shortLabel.toLowerCase()}',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _done(ref, context);
                            if (wasFocus && context.mounted) {
                              context.push('/notes/new?sessionId=${session.id}');
                            }
                          },
                          icon: const Icon(LucideIcons.stickyNote, size: 17),
                          label: const Text('Add note'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            await _done(ref, context);
                            if (context.mounted) context.go('/history');
                          },
                          icon: const Icon(LucideIcons.history, size: 17),
                          label: const Text('History'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextButton(
                    onPressed: () => _done(ref, context),
                    child: const Text('Back to Home'),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _done(WidgetRef ref, BuildContext context) async {
    await ref.read(timerControllerProvider.notifier).dismissCompletion();
    if (context.mounted) context.go('/home');
  }
}


