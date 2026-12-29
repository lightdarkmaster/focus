import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_typography.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/features/timer/widgets/realistic_candle_timer.dart';
import 'package:focus/features/timer/widgets/realistic_hourglass_timer.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/core/theme/app_colors.dart';

/// Physical candle countdown. The candle itself is the timer.
class CandleTimerWidget extends ConsumerStatefulWidget {
  const CandleTimerWidget({super.key, this.expanded = false});

  final bool expanded;

  @override
  ConsumerState<CandleTimerWidget> createState() => _CandleTimerWidgetState();
}

class _CandleTimerWidgetState extends ConsumerState<CandleTimerWidget> {
  SessionType _chosenType = SessionType.focus;
  int _customMinutes = 30;

  int _plannedSeconds(SessionType type, AppSettings settings) {
    switch (type) {
      case SessionType.focus:
        return settings.focusDurationMinutes * 60;
      case SessionType.custom:
        return _customMinutes * 60;
      case SessionType.shortBreak:
        return settings.shortBreakDurationMinutes * 60;
      case SessionType.longBreak:
        return settings.longBreakDurationMinutes * 60;
    }
  }

  void _start(AppSettings settings) {
    ref
        .read(timerControllerProvider.notifier)
        .start(
          type: _chosenType,
          plannedSeconds: _plannedSeconds(_chosenType, settings),
        );
  }

  @override
  Widget build(BuildContext context) {
    final timer = ref.watch(timerControllerProvider);
    final settings = ref.watch(appSettingsProvider);
    final controller = ref.read(timerControllerProvider.notifier);
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final active = timer.active;
    final hasActive = timer.hasActive;
    final displayType = active?.sessionType ?? _chosenType;
    final rawTotal = hasActive
        ? active!.plannedDuration
        : _plannedSeconds(displayType, settings);
    final safeTotalSeconds = rawTotal > 0 ? rawTotal : 1;
    final remainingSeconds = hasActive
        ? timer.remainingSeconds.clamp(0, safeTotalSeconds)
        : safeTotalSeconds;
    final isRunning = timer.isRunning;
    final isComplete = hasActive && remainingSeconds <= 0;
    final isHourglass = settings.timerVisualStyle == TimerVisualStyle.hourglass;

    final media = MediaQuery.sizeOf(context);
    final candleSize = widget.expanded
        ? (media.height < 760 ? 260.0 : 340.0)
        : (media.height < 700 ? 200.0 : 240.0);
    // Avoid clamp(min > max) on very narrow viewports.
    final maxCandleWidth = media.width * (widget.expanded ? 0.82 : 0.72);
    final clampedCandleSize = candleSize > maxCandleWidth
        ? maxCandleWidth
        : candleSize;

    final compact = media.height < 760;
    final candleKey = ValueKey<String>(
      '${active?.sessionId ?? 'idle'}'
      '-${displayType.name}'
      '-${clampedCandleSize.round()}',
    );

    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: <Widget>[
          if (timer.error != null) ...<Widget>[
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'Timer could not restore cleanly: ${timer.error}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: palette.error,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ],
          // The timer visual (candle or hourglass).
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 350),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: settings.timerVisualStyle == TimerVisualStyle.hourglass
                ? RealisticHourglassTimer(
                    key: ValueKey<String>(
                      'hourglass-${active?.sessionId ?? 'idle'}-${displayType.name}-${clampedCandleSize.round()}-${settings.hourglassSandColor.name}-${settings.hourglassFrameStyle.name}-${settings.hourglassParticlesEnabled}',
                    ),
                    remainingDuration: Duration(seconds: remainingSeconds),
                    totalDuration: Duration(seconds: safeTotalSeconds),
                    isRunning: isRunning,
                    isPaused: hasActive && !isRunning && remainingSeconds > 0,
                    themeStyle: settings.hourglassTheme,
                    sessionType: displayType,
                    size: clampedCandleSize,
                    sandColor: settings.hourglassSandColor,
                    frameStyle: settings.hourglassFrameStyle,
                    particlesEnabled: settings.hourglassParticlesEnabled,
                    accentColor: Theme.of(context).colorScheme.primary,
                  )
                : RealisticCandleTimer(
                    key: candleKey,
                    remainingDuration: Duration(seconds: remainingSeconds),
                    totalDuration: Duration(seconds: safeTotalSeconds),
                    isRunning: isRunning,
                    isPaused: hasActive && !isRunning && remainingSeconds > 0,
                    flameStyle: settings.candleAnimation,
                    themeStyle: settings.candleTheme,
                    sessionType: displayType,
                    size: clampedCandleSize,
                  ),
          ),
          SizedBox(height: compact ? 4 : 8),
          Text(
            DurationUtilsX.clock(remainingSeconds),
            style: AppTypography.timerDigits(
              theme.colorScheme.onSurface,
              size: widget.expanded ? (compact ? 44 : 52) : (compact ? 38 : 44),
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 4),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: Text(
              displayType.label,
              key: ValueKey<String>(displayType.name),
              style: theme.textTheme.labelMedium?.copyWith(
                color: theme.colorScheme.primary,
                letterSpacing: 0.4,
              ),
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Padding(
              key: ValueKey<String>(
                !hasActive
                    ? 'idle'
                    : isComplete
                    ? 'complete'
                    : isRunning
                    ? 'running'
                    : 'paused',
              ),
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                !hasActive
                    ? (isHourglass
                          ? 'Settle in and turn the hourglass'
                          : 'Settle in and light your candle')
                    : isComplete
                    ? (isHourglass
                          ? 'All the sand has fallen'
                          : 'Candle burned out')
                    : (isRunning
                          ? (isHourglass
                                ? 'Stay with the flow'
                                : 'Stay with the flame')
                          : (isHourglass
                                ? 'Paused - sand is resting'
                                : 'Paused - flame is resting')),
                style: theme.textTheme.bodySmall,
              ),
            ),
          ),
          if (widget.expanded && !hasActive) ...<Widget>[
            SizedBox(height: compact ? 12 : 20),
            _SessionTypeSelector(
              selected: _chosenType,
              settings: settings,
              onSelect: (type) => setState(() => _chosenType = type),
            ),
            if (_chosenType == SessionType.custom) ...<Widget>[
              const SizedBox(height: 16),
              Row(
                children: <Widget>[
                  Text('Custom duration', style: theme.textTheme.bodyMedium),
                  const Spacer(),
                  Text(
                    '$_customMinutes min',
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              Slider(
                value: _customMinutes.toDouble(),
                min: 1,
                max: 180,
                divisions: 179,
                onChanged: (value) =>
                    setState(() => _customMinutes = value.round()),
              ),
            ],
          ],
          SizedBox(height: compact ? 12 : 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (!hasActive || (!isRunning && !isComplete))
                FilledButton.icon(
                  onPressed: () {
                    if (hasActive) {
                      controller.resume();
                    } else {
                      _start(settings);
                    }
                    // When lighting/resuming from the compact home card, open the immersive timer view.
                    if (!widget.expanded) {
                      context.push('/timer');
                    }
                  },
                  icon: Icon(
                    hasActive
                        ? LucideIcons.play
                        : (isHourglass ? LucideIcons.timer : LucideIcons.flame),
                  ),
                  label: Text(
                    hasActive
                        ? 'Resume'
                        : (isHourglass ? 'Start Hourglass' : 'Light Candle'),
                  ),
                )
              else
                FilledButton.icon(
                  onPressed: controller.pause,
                  icon: const Icon(LucideIcons.pause),
                  label: const Text('Pause'),
                ),
              if (hasActive) ...<Widget>[
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () async {
                    final confirmed = await showConfirmDialog(
                      context,
                      title: 'Reset this candle?',
                      message: 'The candle will be restored to full height. Time already focused will be saved as an interrupted session.',
                      confirmLabel: 'Reset',
                      destructive: false,
                    );
                    if (!mounted) return;
                    if (confirmed) await controller.reset();
                  },
                  child: const Icon(LucideIcons.rotateCcw, size: 18),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: controller.skip,
                  child: const Icon(LucideIcons.skipForward, size: 18),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _SessionTypeSelector extends StatelessWidget {
  const _SessionTypeSelector({
    required this.selected,
    required this.settings,
    required this.onSelect,
  });

  final SessionType selected;
  final AppSettings settings;
  final void Function(SessionType) onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final types = <(SessionType, String)>[
      (SessionType.focus, '${settings.focusDurationMinutes}m Focus'),
      (SessionType.shortBreak, '${settings.shortBreakDurationMinutes}m Break'),
      (SessionType.longBreak, '${settings.longBreakDurationMinutes}m Long'),
      (SessionType.custom, 'Custom'),
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: types.map((entry) {
        final isSelected = entry.$1 == selected;
        return ChoiceChip(
          label: Text(entry.$2),
          selected: isSelected,
          onSelected: (_) => onSelect(entry.$1),
          selectedColor: theme.colorScheme.primary.withValues(alpha: 0.2),
          labelStyle: theme.textTheme.labelMedium?.copyWith(
            color: isSelected ? theme.colorScheme.primary : null,
          ),
        );
      }).toList(),
    );
  }
}
