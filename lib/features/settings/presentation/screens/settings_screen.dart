import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/settings_tile.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          AppCard(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Appearance', style: theme.textTheme.titleMedium),
                const SizedBox(height: 12),
                SegmentedButton<ThemePreference>(
                  segments: const <ButtonSegment<ThemePreference>>[
                    ButtonSegment(
                        value: ThemePreference.light,
                        icon: Icon(LucideIcons.sun),
                        label: Text('Light')),
                    ButtonSegment(
                        value: ThemePreference.dark,
                        icon: Icon(LucideIcons.moon),
                        label: Text('Dark')),
                    ButtonSegment(
                        value: ThemePreference.system,
                        icon: Icon(LucideIcons.monitor),
                        label: Text('System')),
                  ],
                  selected: <ThemePreference>{settings.themeMode},
                  onSelectionChanged: (value) =>
                      notifier.patch((s) => s.copyWith(themeMode: value.first)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            shadow: true,
            child: Column(
              children: <Widget>[
                SettingsTile(
                  icon: LucideIcons.timer,
                  title: 'Timer & focus',
                  subtitle: 'Durations, goals, cycle and animation',
                  value: '${settings.focusDurationMinutes} / '
                      '${settings.shortBreakDurationMinutes} / '
                      '${settings.longBreakDurationMinutes}',
                  onTap: () => context.push('/settings/timer'),
                ),
                SettingsTile(
                  icon: LucideIcons.bell,
                  title: 'Notifications',
                  subtitle: 'Reminders, sound and vibration',
                  value: settings.notificationsEnabled ? 'On' : 'Off',
                  onTap: () => context.push('/settings/notifications'),
                ),
                SettingsTile(
                  icon: LucideIcons.database,
                  title: 'Data & backup',
                  subtitle: 'Export, import and clear local data',
                  onTap: () => context.push('/settings/data'),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            padding: EdgeInsets.zero,
            child: SettingsTile(
              icon: LucideIcons.info,
              title: 'About Candle Focus',
              subtitle: 'Version, privacy and acknowledgements',
              value: 'v1.0.0',
              onTap: () => context.push('/settings/about'),
              isLast: true,
            ),
          ),
          const SizedBox(height: 20),
          Center(
            child: Text(
              'Everything stays on your device.\nNo account, no tracking, no network.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

