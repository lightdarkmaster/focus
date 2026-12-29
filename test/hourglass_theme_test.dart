import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/settings/presentation/screens/timer_settings_screen.dart';
import 'package:focus/features/timer/domain/hourglass_theme.dart';
import 'package:focus/features/timer/widgets/hourglass_painter.dart';
import 'package:focus/shared/providers/app_providers.dart';

void main() {
  test('hourglass theme defaults and persists through settings entries', () {
    final settings = AppSettings.fromSettingEntries(<String, String>{});
    expect(settings.hourglassTheme, HourglassThemeStyle.classicHourglass);

    final withTheme = AppSettings.fromSettingEntries(<String, String>{
      AppConstants.keyHourglassTheme: 'roseGoldHourglass',
    });
    expect(withTheme.hourglassTheme, HourglassThemeStyle.roseGoldHourglass);

    final entries = withTheme.toSettingEntries();
    expect(entries[AppConstants.keyHourglassTheme], 'roseGoldHourglass');
    final roundTrip = AppSettings.fromSettingEntries(entries);
    expect(roundTrip.hourglassTheme, HourglassThemeStyle.roseGoldHourglass);

    // Unknown values fall back safely.
    final corrupted = AppSettings.fromSettingEntries(<String, String>{
      AppConstants.keyHourglassTheme: 'not_a_theme',
    });
    expect(corrupted.hourglassTheme, HourglassThemeStyle.classicHourglass);
  });

  test('hourglass theme styles expose labels and data', () {
    expect(HourglassThemeStyle.values.length, 8);
    for (final style in HourglassThemeStyle.values) {
      expect(style.label, isNotEmpty);
      expect(style.description, isNotEmpty);
    }

    final classic = HourglassThemeData.forStyle(
      HourglassThemeStyle.classicHourglass,
    );
    final golden = HourglassThemeData.forStyle(
      HourglassThemeStyle.goldenHourglass,
    );
    final vintage = HourglassThemeData.forStyle(
      HourglassThemeStyle.vintageHourglass,
    );
    final minimalist = HourglassThemeData.forStyle(
      HourglassThemeStyle.minimalistHourglass,
    );
    final obsidian = HourglassThemeData.forStyle(
      HourglassThemeStyle.obsidianHourglass,
    );
    final roseGold = HourglassThemeData.forStyle(
      HourglassThemeStyle.roseGoldHourglass,
    );
    final ocean = HourglassThemeData.forStyle(
      HourglassThemeStyle.oceanBlueHourglass,
    );
    final rustic = HourglassThemeData.forStyle(
      HourglassThemeStyle.woodenRusticHourglass,
    );

    expect(classic.hasSupports, isTrue);
    expect(golden.hasSupports, isTrue);
    expect(vintage.hasSupports, isTrue);
    expect(minimalist.hasSupports, isFalse);
    expect(obsidian.hasSupports, isTrue);
    expect(roseGold.hasSupports, isTrue);
    expect(ocean.hasSupports, isTrue);
    expect(rustic.hasSupports, isTrue);

    final sands = <List<List<Color>>>[
      [
        [classic.sand, classic.sandDark],
      ],
      [
        [golden.sand, golden.sandDark],
      ],
      [
        [vintage.sand, vintage.sandDark],
      ],
      [
        [minimalist.sand, minimalist.sandDark],
      ],
      [
        [obsidian.sand, obsidian.sandDark],
      ],
      [
        [roseGold.sand, roseGold.sandDark],
      ],
      [
        [ocean.sand, ocean.sandDark],
      ],
      [
        [rustic.sand, rustic.sandDark],
      ],
    ];
    for (var i = 0; i < sands.length; i++) {
      for (var j = i + 1; j < sands.length; j++) {
        expect(sands[i], isNot(equals(sands[j])));
      }
    }
  });

  test('hourglass grain population matches timer progress', () {
    final theme = HourglassThemeData.forStyle(
      HourglassThemeStyle.classicHourglass,
    );
    const size = 280.0;
    final total = (size * 4.2).round().clamp(600, 1600);

    // Fully remaining: all grains in the upper chamber.
    final full = generateHourglassGrains(
      theme: theme,
      progress: 1.0,
      isRunning: false,
      flowT: 0,
      size: size,
    );
    expect(full.length, total);
    final height = size * 1.28;
    final midY = (height * 0.1 + height * 0.9) / 2;
    for (final grain in full) {
      // Upper chamber grains stay at or below the neck line.
      expect(grain.y, lessThanOrEqualTo(midY));
    }

    // Fully complete: no grains in the upper chamber.
    final empty = generateHourglassGrains(
      theme: theme,
      progress: 0.0,
      isRunning: false,
      flowT: 0,
      size: size,
    );
    expect(empty.length, total);
    for (final grain in empty) {
      expect(grain.y, greaterThan(midY));
    }

    // Halfway: grain counts split between chambers.
    final half = generateHourglassGrains(
      theme: theme,
      progress: 0.5,
      isRunning: false,
      flowT: 0,
      size: size,
    );
    expect(half.length, total);
    expect(half.where((g) => g.y <= midY).length, (total * 0.5).round());

    // Deterministic generation for a given progress.
    final a = generateHourglassGrains(
      theme: theme,
      progress: 0.4,
      isRunning: false,
      flowT: 0,
      size: size,
    );
    final b = generateHourglassGrains(
      theme: theme,
      progress: 0.4,
      isRunning: false,
      flowT: 0,
      size: size,
    );
    expect(a, b);
  });

  testWidgets('timer settings render with hourglass visual selected', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          appSettingsProvider.overrideWith(
            () => _TestAppSettingsNotifier(
              const AppSettings(
                timerVisualStyle: TimerVisualStyle.hourglass,
                hourglassTheme: HourglassThemeStyle.obsidianHourglass,
              ),
            ),
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.dark(),
          darkTheme: AppTheme.dark(),
          home: const Scaffold(body: TimerSettingsScreen()),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    expect(tester.takeException(), isNull);
    // Hourglass is selected (timer visual style) so the screen builds the
    // hourglass branch without error.
    expect(find.text('Session lengths'), findsOneWidget);
  });
}

class _TestAppSettingsNotifier extends AppSettingsNotifier {
  _TestAppSettingsNotifier(this._initial);
  final AppSettings _initial;

  @override
  AppSettings build() => _initial;
}
