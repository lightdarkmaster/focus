import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/features/timer/widgets/candle_timer_widget.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/glass.dart';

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
        .where(
          (p) => p.id == (timer.active?.presetId ?? settings.defaultPresetId),
        )
        .firstOrNull;

    return Scaffold(
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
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
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
          child: SizedBox.expand(
            child: GlassPanel(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
              borderRadius: 32,
              glow: true,
              glowColor: theme.colorScheme.primary,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: <Widget>[
                          Text(
                            preset?.name ?? 'Free focus',
                            style: theme.textTheme.titleMedium?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 20),
                          const CandleTimerWidget(expanded: true),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
