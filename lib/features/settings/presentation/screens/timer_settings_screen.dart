import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/widgets/realistic_candle_timer.dart';
import 'package:focus/features/timer/widgets/realistic_hourglass_timer.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/settings_tile.dart';

class TimerSettingsScreen extends ConsumerWidget {
  const TimerSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Timer & Focus')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Session lengths', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Changes apply to the next session you start.',
                  style: theme.textTheme.bodySmall,
                ),
                _SliderSetting(
                  label: 'Focus',
                  value: settings.focusDurationMinutes,
                  min: AppConstants.minDurationMinutes,
                  max: 120,
                  onChanged: (v) => notifier.patch(
                    (s) => s.copyWith(focusDurationMinutes: v),
                  ),
                ),
                _SliderSetting(
                  label: 'Short break',
                  value: settings.shortBreakDurationMinutes,
                  min: 1,
                  max: 45,
                  onChanged: (v) => notifier.patch(
                    (s) => s.copyWith(shortBreakDurationMinutes: v),
                  ),
                ),
                _SliderSetting(
                  label: 'Long break',
                  value: settings.longBreakDurationMinutes,
                  min: 1,
                  max: 60,
                  onChanged: (v) => notifier.patch(
                    (s) => s.copyWith(longBreakDurationMinutes: v),
                  ),
                ),
                _SliderSetting(
                  label: 'Long break every',
                  value: settings.longBreakInterval,
                  min: AppConstants.minLongBreakInterval,
                  max: AppConstants.maxLongBreakInterval,
                  suffix: 'sessions',
                  onChanged: (v) =>
                      notifier.patch((s) => s.copyWith(longBreakInterval: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Daily goal', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'A gentle target shown on Home and Analytics.',
                  style: theme.textTheme.bodySmall,
                ),
                _SliderSetting(
                  label: 'Focus per day',
                  value: settings.dailyFocusGoalSeconds ~/ 60,
                  min: AppConstants.minDailyGoalMinutes,
                  max: AppConstants.maxDailyGoalMinutes,
                  onChanged: (v) => notifier.patch(
                    (s) => s.copyWith(dailyFocusGoalSeconds: v * 60),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Timer visual', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Choose how your focus timer is displayed.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                SegmentedButton<TimerVisualStyle>(
                  segments: TimerVisualStyle.values
                      .map((e) => ButtonSegment(value: e, label: Text(e.label)))
                      .toList(),
                  selected: <TimerVisualStyle>{settings.timerVisualStyle},
                  onSelectionChanged: (value) {
                    if (value.isEmpty) return;
                    notifier.patch(
                      (s) => s.copyWith(timerVisualStyle: value.first),
                    );
                  },
                ),
              ],
            ),
          ),
          if (settings.timerVisualStyle == TimerVisualStyle.candle) ...<Widget>[
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Candle theme', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Choose the candle you want to burn during focus.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  _CandleThemePicker(
                    selected: settings.candleTheme,
                    flameStyle: settings.candleAnimation,
                    onSelect: (style) =>
                        notifier.patch((s) => s.copyWith(candleTheme: style)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Flame style', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Control how the flame moves while the candle burns.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  SegmentedButton<CandleAnimation>(
                    segments: CandleAnimation.values
                        .map(
                          (e) => ButtonSegment(value: e, label: Text(e.label)),
                        )
                        .toList(),
                    selected: <CandleAnimation>{settings.candleAnimation},
                    onSelectionChanged: (value) {
                      if (value.isEmpty) return;
                      notifier.patch(
                        (s) => s.copyWith(candleAnimation: value.first),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
          if (settings.timerVisualStyle ==
              TimerVisualStyle.hourglass) ...<Widget>[
            const SizedBox(height: 16),
            AppCard(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text('Hourglass theme', style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Text(
                    'Choose the hourglass design used while an hourglass timer runs.',
                    style: theme.textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  _HourglassThemePicker(
                    selected: settings.hourglassTheme,
                    sandColor: settings.hourglassSandColor,
                    frameStyle: settings.hourglassFrameStyle,
                    onSelect: (style) => notifier.patch(
                      (s) => s.copyWith(hourglassTheme: style),
                    ),
                  ),
                ],
              ),
            ),
          ],
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                SettingsTile(
                  icon: LucideIcons.play,
                  title: 'Auto-start breaks',
                  subtitle: 'Begin the break as soon as focus completes',
                  switchValue: settings.autoStartBreaks,
                  onSwitchChanged: (v) =>
                      notifier.patch((s) => s.copyWith(autoStartBreaks: v)),
                ),
                SettingsTile(
                  icon: LucideIcons.rotateCw,
                  title: 'Auto-start focus',
                  subtitle: 'Begin the next focus after a break',
                  switchValue: settings.autoStartFocus,
                  onSwitchChanged: (v) =>
                      notifier.patch((s) => s.copyWith(autoStartFocus: v)),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.fromLTRB(0, 8, 0, 4),
                  child: Text('Behavior', style: theme.textTheme.titleMedium),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Sound'),
                  value: settings.soundEffects,
                  onChanged: (v) =>
                      notifier.patch((s) => s.copyWith(soundEffects: v)),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Vibration'),
                  value: settings.vibration,
                  onChanged: (v) =>
                      notifier.patch((s) => s.copyWith(vibration: v)),
                ),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Keep screen on'),
                  subtitle: const Text(
                    'Prevent the screen from sleeping during a session',
                  ),
                  value: settings.keepScreenOn,
                  onChanged: (v) =>
                      notifier.patch((s) => s.copyWith(keepScreenOn: v)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Week starts on', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  children: StartOfWeek.values.map((day) {
                    return ChoiceChip(
                      label: Text(day.label),
                      selected: settings.startOfWeek == day,
                      onSelected: (_) =>
                          notifier.patch((s) => s.copyWith(startOfWeek: day)),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Center(
            child: Text(
              'Current goal: ${DurationUtilsX.compact(settings.dailyFocusGoalSeconds)}',
              style: theme.textTheme.bodySmall,
            ),
          ),
        ],
      ),
    );
  }
}

class _CandleThemePicker extends StatelessWidget {
  const _CandleThemePicker({
    required this.selected,
    required this.flameStyle,
    required this.onSelect,
  });

  final CandleThemeStyle selected;
  final CandleAnimation flameStyle;
  final ValueChanged<CandleThemeStyle> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 236,
      ),
      itemCount: CandleThemeStyle.values.length,
      itemBuilder: (context, index) {
        final style = CandleThemeStyle.values[index];
        final isSelected = style == selected;
        final isDark = theme.brightness == Brightness.dark;
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onSelect(style),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: isDark
                  ? Colors.white.withValues(alpha: isSelected ? 0.10 : 0.05)
                  : Colors.white.withValues(alpha: isSelected ? 0.72 : 0.52),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.9)
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.white.withValues(alpha: 0.65)),
                width: isSelected ? 1.6 : 1,
              ),
              boxShadow: isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.18,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: RealisticCandleTimer(
                        remainingDuration: const Duration(
                          minutes: 12,
                          seconds: 30,
                        ),
                        totalDuration: const Duration(minutes: 25),
                        isRunning: false,
                        isPaused: false,
                        themeStyle: style,
                        flameStyle: flameStyle,
                        sessionType: SessionType.focus,
                        size: 92,
                        preview: true,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  style.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isSelected ? theme.colorScheme.primary : null,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  style.description,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HourglassThemePicker extends StatelessWidget {
  const _HourglassThemePicker({
    required this.selected,
    required this.sandColor,
    required this.frameStyle,
    required this.onSelect,
  });

  final HourglassThemeStyle selected;
  final HourglassSandColor sandColor;
  final HourglassFrameStyle frameStyle;
  final ValueChanged<HourglassThemeStyle> onSelect;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        mainAxisExtent: 236,
      ),
      itemCount: HourglassThemeStyle.values.length,
      itemBuilder: (context, index) {
        final style = HourglassThemeStyle.values[index];
        final isSelected = style == selected;
        final isDark = theme.brightness == Brightness.dark;
        return InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: () => onSelect(style),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(18),
              color: isDark
                  ? Colors.white.withValues(alpha: isSelected ? 0.10 : 0.05)
                  : Colors.white.withValues(alpha: isSelected ? 0.72 : 0.52),
              border: Border.all(
                color: isSelected
                    ? theme.colorScheme.primary.withValues(alpha: 0.9)
                    : (isDark
                          ? Colors.white.withValues(alpha: 0.10)
                          : Colors.white.withValues(alpha: 0.65)),
                width: isSelected ? 1.6 : 1,
              ),
              boxShadow: isSelected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: theme.colorScheme.primary.withValues(
                          alpha: 0.18,
                        ),
                        blurRadius: 18,
                        offset: const Offset(0, 8),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: <Widget>[
                Expanded(
                  child: IgnorePointer(
                    child: ExcludeSemantics(
                      child: RealisticHourglassTimer(
                        remainingDuration: const Duration(
                          minutes: 12,
                          seconds: 30,
                        ),
                        totalDuration: const Duration(minutes: 25),
                        isRunning: false,
                        themeStyle: style,
                        sandColor: sandColor,
                        frameStyle: frameStyle,
                        particlesEnabled: false,
                        sessionType: SessionType.focus,
                        size: 92,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  style.label,
                  style: theme.textTheme.labelLarge?.copyWith(
                    color: isSelected ? theme.colorScheme.primary : null,
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(
                  style.description,
                  style: theme.textTheme.bodySmall,
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SliderSetting extends StatelessWidget {
  const _SliderSetting({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
    this.suffix = 'min',
  });

  final String label;
  final int value;
  final int min;
  final int max;
  final ValueChanged<int> onChanged;
  final String suffix;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: 8,
          runSpacing: 4,
          children: <Widget>[
            Text(label, style: theme.textTheme.bodyLarge),
            Text(
              '$value $suffix',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
        Slider(
          value: value.toDouble(),
          min: min.toDouble(),
          max: math.max(max, value).toDouble(),
          divisions: math.max(max, value) - min,
          onChanged: (v) => onChanged(v.round()),
        ),
      ],
    );
  }
}
