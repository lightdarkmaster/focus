import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/settings/data/settings_repository.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/settings/presentation/screens/timer_settings_screen.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/widgets/realistic_candle_timer.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

Widget _wrap(Widget child, ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(body: child),
    ),
  );
}

Future<TestHarness> _harness(WidgetTester tester) async {
  final harness = (await tester.runAsync(() async {
    final harness = await createHarness();
    await harness.container.read(sharedPreferencesProvider.future);
    await harness.container.read(appSettingsProvider.notifier).load();
    return harness;
  }))!;
  addTearDown(harness.dispose);
  return harness;
}

void main() {
  setUpAll(() {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  test('settings parsing and copyWith clamp corrupted values safely', () {
    final settings = AppSettings.fromSettingEntries(<String, String>{
      AppConstants.keyFocusDuration: '-50',
      AppConstants.keyShortBreakDuration: 'not-a-number',
      AppConstants.keyLongBreakDuration: '999999',
      AppConstants.keyLongBreakInterval: '0',
      AppConstants.keyDailyFocusGoal: '1',
      AppConstants.keyFocusCycleCount: '-3',
      AppConstants.keyCandleTheme: 'unknown_theme',
      AppConstants.keyCandleAnimation: 'unknown_flame',
      AppConstants.keyStartOfWeek: 'Funday',
    });

    expect(settings.focusDurationMinutes, AppConstants.minDurationMinutes);
    expect(
      settings.shortBreakDurationMinutes,
      AppConstants.defaultShortBreakMinutes,
    );
    expect(settings.longBreakDurationMinutes, AppConstants.maxDurationMinutes);
    expect(settings.longBreakInterval, AppConstants.minLongBreakInterval);
    expect(
      settings.dailyFocusGoalSeconds,
      AppConstants.minDailyGoalMinutes * 60,
    );
    expect(settings.focusCycleCount, 0);
    expect((settings as dynamic).candleTheme, CandleThemeStyle.classicIvory);
    expect(settings.candleAnimation, CandleAnimation.gentle);
    expect(settings.startOfWeek, StartOfWeek.monday);

    final patched = settings.copyWith(
      focusDurationMinutes: 0,
      dailyFocusGoalSeconds: 99999999,
      longBreakInterval: 99,
      focusCycleCount: -1,
    );
    expect(patched.focusDurationMinutes, AppConstants.minDurationMinutes);
    expect(
      patched.dailyFocusGoalSeconds,
      AppConstants.maxDailyGoalMinutes * 60,
    );
    expect(patched.longBreakInterval, AppConstants.maxLongBreakInterval);
    expect(patched.focusCycleCount, 0);
  });

  testWidgets('timer settings display values and persist theme selection', (
    tester,
  ) async {
    final harness = await _harness(tester);

    await tester.pumpWidget(
      _wrap(const TimerSettingsScreen(), harness.container),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('25 min'), findsOneWidget);
    expect(find.text('5 min'), findsOneWidget);
    expect(find.text('15 min'), findsOneWidget);
    expect(find.text('4 sessions'), findsOneWidget);
    expect(find.textContaining('Focus per day'), findsOneWidget);

    final goldenAmber = find.text('Golden Amber');
    await tester.scrollUntilVisible(
      goldenAmber,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();
    await tester.ensureVisible(goldenAmber);
    await tester.pumpAndSettle();
    await tester.tap(goldenAmber);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpAndSettle();

    final saved = await tester.runAsync(
      () => SettingsRepository(harness.db).load(),
    );
    expect((saved as dynamic).candleTheme, CandleThemeStyle.goldenAmber);
    expect(
      (harness.container.read(appSettingsProvider) as dynamic).candleTheme,
      CandleThemeStyle.goldenAmber,
    );
  });

  testWidgets('candle visual state follows remaining and total duration', (
    tester,
  ) async {
    final container = ProviderContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      _wrap(
        RealisticCandleTimer(
          remainingDuration: const Duration(minutes: 10),
          totalDuration: const Duration(minutes: 25),
          isRunning: true,
          sessionType: SessionType.focus,
          size: 200,
        ),
        container,
      ),
    );
    await tester.pump();
    final node = tester.getSemantics(find.bySemanticsLabel('Candle timer'));
    expect(node.label, 'Candle timer');
    expect(node.value, '40 percent remaining');

    await tester.pumpWidget(
      _wrap(
        const RealisticCandleTimer(
          remainingDuration: Duration.zero,
          totalDuration: Duration(minutes: 25),
          isRunning: false,
          sessionType: SessionType.focus,
          size: 200,
        ),
        container,
      ),
    );
    await tester.pump();
    final finishedNode = tester.getSemantics(
      find.bySemanticsLabel('Candle timer'),
    );
    expect(finishedNode.value, '0 percent remaining');
    await tester.pump(const Duration(milliseconds: 800));
  });
}
