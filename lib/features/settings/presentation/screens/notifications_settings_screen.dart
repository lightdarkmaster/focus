import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/app_dialogs.dart';
import 'package:focus/shared/widgets/settings_tile.dart';

class NotificationsSettingsScreen extends ConsumerWidget {
  const NotificationsSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    final notifier = ref.read(appSettingsProvider.notifier);

    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
        children: <Widget>[
          AppCard(
            padding: EdgeInsets.zero,
            child: Column(
              children: <Widget>[
                SettingsTile(
                  icon: LucideIcons.bell,
                  title: 'Enable notifications',
                  subtitle: 'Session completion and goal reminders',
                  switchValue: settings.notificationsEnabled,
                  onSwitchChanged: (value) async {
                    if (value) {
                      final granted = await ref
                          .read(notificationServiceProvider)
                          .requestPermission();
                      if (!granted && context.mounted) {
                        showAppSnackBar(
                          context,
                          'Notification permission was not granted',
                          isError: true,
                        );
                        return;
                      }
                    }
                    await notifier.patch(
                        (s) => s.copyWith(notificationsEnabled: value));
                    await ref
                        .read(timerControllerProvider.notifier)
                        .refresh();
                  },
                ),
                SettingsTile(
                  icon: LucideIcons.checkCircle2,
                  title: 'Session completion',
                  subtitle: 'Notify when a focus or break session ends',
                  switchValue: settings.completionNotifications,
                  onSwitchChanged: (value) async {
                    await notifier.patch(
                        (s) => s.copyWith(completionNotifications: value));
                    await ref
                        .read(timerControllerProvider.notifier)
                        .refresh();
                  },
                ),
                SettingsTile(
                  icon: LucideIcons.target,
                  title: 'Daily goal reached',
                  subtitle: 'Celebrate once you hit your daily target',
                  switchValue: settings.dailyGoalNotifications,
                  onSwitchChanged: (value) => notifier.patch(
                      (s) => s.copyWith(dailyGoalNotifications: value)),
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
                  icon: LucideIcons.volume2,
                  title: 'Sound',
                  subtitle: 'Play a gentle chime with notifications',
                  switchValue: settings.soundEffects,
                  onSwitchChanged: (value) =>
                      notifier.patch((s) => s.copyWith(soundEffects: value)),
                ),
                SettingsTile(
                  icon: LucideIcons.vibrate,
                  title: 'Vibration',
                  subtitle: 'Haptic cue when a session completes',
                  switchValue: settings.vibration,
                  onSwitchChanged: (value) =>
                      notifier.patch((s) => s.copyWith(vibration: value)),
                  isLast: true,
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          TextButton.icon(
            onPressed: () async {
              final granted = await ref
                  .read(notificationServiceProvider)
                  .requestPermission();
              if (context.mounted) {
                showAppSnackBar(
                  context,
                  granted
                      ? 'Notifications are allowed'
                      : 'Enable notifications in system settings',
                  isError: !granted,
                );
              }
            },
            icon: const Icon(LucideIcons.shieldCheck, size: 18),
            label: const Text('Check notification permission'),
          ),
        ],
      ),
    );
  }
}

