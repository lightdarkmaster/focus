import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/candle_flame.dart';

class AboutScreen extends ConsumerWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('About')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
        children: <Widget>[
          Center(
            child: Column(
              children: <Widget>[
                Container(
                  width: 112,
                  height: 130,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary.withValues(alpha: 0.1),
                  ),
                  child: const Center(child: CandleFlame(size: 48)),
                ),
                const SizedBox(height: 18),
                Text(
                  AppConstants.appName,
                  style: theme.textTheme.displayMedium,
                ),
                const SizedBox(height: 6),
                Text(
                  'Version ${AppConstants.appVersion}',
                  style: theme.textTheme.bodySmall,
                ),
                const SizedBox(height: 6),
                Text(
                  AppConstants.appTagline,
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Private by design', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                Text(
                  'Candle Focus stores your timer sessions, notes, and '
                  'preferences locally on this device using SQLite. There are '
                  'no accounts, analytics services, or network calls. '
                  'Notifications are scheduled locally on your device.',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: 16),
                Row(
                  children: <Widget>[
                    Icon(
                      LucideIcons.shieldCheck,
                      size: 18,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        '100% offline · Your data stays yours',
                        style: theme.textTheme.labelMedium,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text('Built with', style: theme.textTheme.titleMedium),
                const SizedBox(height: 10),
                Text(
                  'Flutter & Dart · Riverpod · go_router · SQLite (sqflite) · '
                  'fl_chart · flutter_local_notifications · Lucide icons',
                  style: theme.textTheme.bodyMedium,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Center(
            child: Text(
              'Take a breath. One candle at a time.',
              style: theme.textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
