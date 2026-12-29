import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';

class AppearanceSettingsScreen extends ConsumerWidget {
  const AppearanceSettingsScreen({super.key});

  static const List<Color> _accentChoices = <Color>[
    Color(0xFFD4A373), // Candle Amber
    Color(0xFF4A90B8), // Ocean Blue
    Color(0xFF6A9A6A), // Forest Green
    Color(0xFFC97B84), // Rose
    Color(0xFF9A8AC0), // Lavender
    Color(0xFFE0E0E0), // Pure Black accent
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Appearance')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Color theme', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Choose a preset or pick a custom accent color.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: AppColorTheme.values.map((t) {
                    final selected =
                        settings.colorTheme == t &&
                        settings.customAccentColorValue == null;
                    final color = _colorForTheme(t);
                    return _Swatch(
                      label: t.label,
                      color: color,
                      selected: selected,
                      onTap: () => notifier.patch(
                        (s) => s.copyWith(
                          colorTheme: t,
                          clearCustomAccentColor: true,
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 16),
                Text('Custom accent', style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: _accentChoices.map((c) {
                    final selected =
                        settings.customAccentColorValue == c.toARGB32();
                    return GestureDetector(
                      onTap: () => notifier.patch(
                        (s) => s.copyWith(customAccentColorValue: c.toARGB32()),
                      ),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 160),
                        width: 34,
                        height: 34,
                        decoration: BoxDecoration(
                          color: c,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: selected
                                ? theme.colorScheme.onSurface
                                : Colors.white.withValues(alpha: 0.4),
                            width: selected ? 2.4 : 1,
                          ),
                        ),
                        child: selected
                            ? Icon(Icons.check, size: 18, color: _onColor(c))
                            : null,
                      ),
                    );
                  }).toList(),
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
                Text('Mode', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SegmentedButton<ThemePreference>(
                  segments: const <ButtonSegment<ThemePreference>>[
                    ButtonSegment(
                      value: ThemePreference.light,
                      label: Text('Light'),
                    ),
                    ButtonSegment(
                      value: ThemePreference.dark,
                      label: Text('Dark'),
                    ),
                    ButtonSegment(
                      value: ThemePreference.system,
                      label: Text('System'),
                    ),
                  ],
                  selected: <ThemePreference>{settings.themeMode},
                  onSelectionChanged: (v) =>
                      notifier.patch((s) => s.copyWith(themeMode: v.first)),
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
                Text('Font', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Preview and choose the app typeface.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                RadioGroup<AppFontFamily>(
                  groupValue: settings.fontFamily,
                  onChanged: (v) => notifier.patch(
                    (s) => s.copyWith(fontFamily: v ?? AppFontFamily.system),
                  ),
                  child: Column(
                    children: AppFontFamily.values.map((f) {
                      final selected = settings.fontFamily == f;
                      return RadioListTile<AppFontFamily>(
                        value: f,
                        contentPadding: EdgeInsets.zero,
                        title: Text(
                          f.label,
                          style: TextStyle(
                            fontFamily: f.fontFamily,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        subtitle: Text(
                          'Focus calmly, one session at a time.',
                          style: TextStyle(fontFamily: f.fontFamily),
                        ),
                        secondary: selected
                            ? Icon(
                                Icons.check_circle,
                                color: theme.colorScheme.primary,
                              )
                            : null,
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 8),
                Text('Text size', style: theme.textTheme.titleSmall),
                const SizedBox(height: 10),
                SegmentedButton<AppTextScale>(
                  segments: AppTextScale.values
                      .map((s) => ButtonSegment(value: s, label: Text(s.label)))
                      .toList(),
                  selected: <AppTextScale>{settings.textScale},
                  onSelectionChanged: (v) =>
                      notifier.patch((st) => st.copyWith(textScale: v.first)),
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
                Text('Hourglass', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Customize the hourglass look and motion.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<HourglassSandColor>(
                  isExpanded: true,
                  initialValue: settings.hourglassSandColor,
                  decoration: const InputDecoration(labelText: 'Sand color'),
                  items: HourglassSandColor.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      notifier.patch((s) => s.copyWith(hourglassSandColor: v));
                    }
                  },
                ),
                const SizedBox(height: 12),
                DropdownButtonFormField<HourglassFrameStyle>(
                  isExpanded: true,
                  initialValue: settings.hourglassFrameStyle,
                  decoration: const InputDecoration(labelText: 'Frame style'),
                  items: HourglassFrameStyle.values
                      .map(
                        (e) => DropdownMenuItem(value: e, child: Text(e.label)),
                      )
                      .toList(),
                  onChanged: (v) {
                    if (v != null) {
                      notifier.patch((s) => s.copyWith(hourglassFrameStyle: v));
                    }
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile.adaptive(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Falling-grain animation'),
                  subtitle: const Text(
                    'Animate sand grains while the hourglass runs',
                  ),
                  value: settings.hourglassParticlesEnabled,
                  onChanged: (v) => notifier.patch(
                    (s) => s.copyWith(hourglassParticlesEnabled: v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Reset', style: theme.textTheme.titleMedium),
                const SizedBox(height: 6),
                Text(
                  'Restore appearance and timer preferences to defaults.',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                OutlinedButton.icon(
                  onPressed: () async {
                    final ok = await showDialog<bool>(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: const Text('Reset to default?'),
                        content: const Text(
                          'This will restore appearance and customization settings to their defaults.',
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context, false),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: () => Navigator.pop(context, true),
                            child: const Text('Reset'),
                          ),
                        ],
                      ),
                    );
                    if (ok == true) {
                      notifier.update(const AppSettings());
                    }
                  },
                  icon: const Icon(Icons.restart_alt),
                  label: const Text('Reset to default'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  static Color _colorForTheme(AppColorTheme t) {
    switch (t) {
      case AppColorTheme.candleAmber:
        return const Color(0xFFD4A373);
      case AppColorTheme.oceanBlue:
        return const Color(0xFF4A90B8);
      case AppColorTheme.forestGreen:
        return const Color(0xFF6A9A6A);
      case AppColorTheme.rose:
        return const Color(0xFFC97B84);
      case AppColorTheme.lavender:
        return const Color(0xFF9A8AC0);
      case AppColorTheme.pureBlack:
        return const Color(0xFF111111);
    }
  }

  static Color _onColor(Color c) {
    return c.computeLuminance() > 0.45 ? Colors.black : Colors.white;
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 92,
        child: Column(
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 160),
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? theme.colorScheme.primary : Colors.white24,
                  width: selected ? 2.4 : 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: color.withValues(alpha: 0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: selected
                  ? Icon(
                      Icons.check,
                      color: color.computeLuminance() > 0.45
                          ? Colors.black
                          : Colors.white,
                    )
                  : null,
            ),
            const SizedBox(height: 6),
            Text(
              label,
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
              maxLines: 2,
            ),
          ],
        ),
      ),
    );
  }
}
