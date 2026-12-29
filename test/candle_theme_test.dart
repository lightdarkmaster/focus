import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/settings/data/settings_repository.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/settings/presentation/screens/timer_settings_screen.dart';
import 'package:focus/features/timer/domain/candle_theme.dart';
import 'package:focus/features/timer/domain/timer_session.dart';
import 'package:focus/features/timer/widgets/candle_painter.dart';
import 'package:focus/features/timer/widgets/realistic_candle_timer.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

CandleDynamicPainter _dynamicPainter(WidgetTester tester) {
  return tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((w) => w.painter)
      .whereType<CandleDynamicPainter>()
      .single;
}

Widget _app(Widget child) {
  return MaterialApp(
    theme: AppTheme.dark(),
    darkTheme: AppTheme.dark(),
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  setUpAll(() {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  test('candle theme defaults, legacy ids and persistence', () {
    final defaults = AppSettings.fromSettingEntries(<String, String>{});
    expect(defaults.candleTheme, CandleThemeStyle.classic);

    final legacy = <String, CandleThemeStyle>{
      'classicIvory': CandleThemeStyle.classic,
      'goldenAmber': CandleThemeStyle.classic,
      'midnightBlack': CandleThemeStyle.obsidian,
      'lavender': CandleThemeStyle.royal,
      'rose': CandleThemeStyle.rose,
      'forestGreen': CandleThemeStyle.forest,
      'unknown': CandleThemeStyle.classic,
    };
    for (final entry in legacy.entries) {
      final parsed = AppSettings.fromSettingEntries(<String, String>{
        AppConstants.keyCandleTheme: entry.key,
      });
      expect(parsed.candleTheme, entry.value, reason: entry.key);
    }

    for (final style in CandleThemeStyle.values) {
      final settings = AppSettings.fromSettingEntries(<String, String>{
        AppConstants.keyCandleTheme: style.name,
      });
      expect(settings.candleTheme, style);
      final entries = settings.toSettingEntries();
      expect(entries[AppConstants.keyCandleTheme], style.name);
      expect(AppSettings.fromSettingEntries(entries).candleTheme, style);
    }
  });

  test('six redesigned candle themes expose distinct structures', () {
    expect(CandleThemeStyle.values.length, 6);
    expect(CandleThemeStyle.values.map((s) => s.label).toList(), <String>[
      'Classic',
      'Ocean',
      'Forest',
      'Rose',
      'Obsidian',
      'Royal',
    ]);
    for (final style in CandleThemeStyle.values) {
      expect(style.description, isNotEmpty);
      final theme = CandleTheme.forStyle(style);
      expect(theme.label, style.label);
      expect(theme.description, style.description);
      expect(theme.style, style);
    }
    final themes = CandleTheme.values;
    expect(themes.map((t) => t.shape).toSet().length, themes.length);
    expect(themes.map((t) => t.holder).toSet().length, themes.length);
    expect(themes.map((t) => t.flameStyle).toSet().length, themes.length);
    expect(
      themes.map((t) => t.dripBehavior.style).toSet().length,
      themes.length,
    );
    expect(themes.map((t) => t.waxTexture).toSet().length, themes.length);
    expect(
      themes.map((t) => (t.waxTop, t.waxMid, t.waxShadow)).toSet().length,
      themes.length,
    );

    // Flame and drips are anchored to each shape.
    for (final theme in themes) {
      final layout = CandleSceneLayout.resolve(theme, 280, 0.5);
      expect(layout.units, isNotEmpty);
      for (final unit in layout.units) {
        expect(unit.wickTop.dy, lessThan(unit.baseY));
        expect(unit.flameHeight, greaterThan(0));
        expect(unit.flameWidth, greaterThan(0));
        expect(layout.cx, 140);
      }
    }
    final classic = CandleSceneLayout.resolve(CandleTheme.classic, 280, 0.5);
    final ocean = CandleSceneLayout.resolve(CandleTheme.ocean, 280, 0.5);
    final forest = CandleSceneLayout.resolve(CandleTheme.forest, 280, 0.5);
    final rose = CandleSceneLayout.resolve(CandleTheme.rose, 280, 0.5);
    final obsidian = CandleSceneLayout.resolve(CandleTheme.obsidian, 280, 0.5);
    final royal = CandleSceneLayout.resolve(CandleTheme.royal, 280, 0.5);

    expect(
      ocean.units.first.bodyWidth,
      greaterThan(classic.units.first.bodyWidth),
    );
    expect(
      forest.units.first.wickBase.dy,
      closeTo(forest.units.first.topY, 0.01),
    );
    expect(
      ocean.units.first.wickBase.dy,
      closeTo(ocean.units.first.topY, 0.01),
    );
    expect(
      rose.units.first.wickBase.dy,
      greaterThan(rose.units.first.topY),
      reason: 'Rose flame sits inside the central petal bud.',
    );
    expect(rose.units.first.topY, greaterThan(classic.units.first.topY));
    expect(
      obsidian.units.first.bodyWidth,
      lessThan(ocean.units.first.bodyWidth),
    );
    expect(royal.units.length, 3);
    expect(
      royal.units.map((u) => u.topY).toSet().length,
      3,
      reason: 'Royal cluster candles must have different heights.',
    );
    expect(
      royal.units.map((u) => u.baseY).toSet().length,
      3,
      reason: 'Royal candles sit at different candelabrum cup heights.',
    );
  });

  test(
    'candle heights follow progress and residual wax remains in jar/rose',
    () {
      final classicFull = CandleSceneLayout.resolve(
        CandleTheme.classic,
        280,
        1.0,
      );
      final classicHalf = CandleSceneLayout.resolve(
        CandleTheme.classic,
        280,
        0.5,
      );
      final classicEmpty = CandleSceneLayout.resolve(
        CandleTheme.classic,
        280,
        0.0,
      );
      expect(classicFull.units.first.currentHeight, greaterThan(100));
      expect(
        classicHalf.units.first.currentHeight,
        closeTo(classicFull.units.first.currentHeight * 0.5, 0.01),
      );
      expect(classicEmpty.units.first.currentHeight, 0);

      final jarEmpty = CandleSceneLayout.resolve(CandleTheme.forest, 280, 0.0);
      final roseEmpty = CandleSceneLayout.resolve(CandleTheme.rose, 280, 0.0);
      expect(jarEmpty.units.first.currentHeight, greaterThan(0));
      expect(roseEmpty.units.first.currentHeight, greaterThan(0));
    },
  );

  testWidgets('pause stops melting but the flame keeps flickering', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        const RealisticCandleTimer(
          remainingDuration: Duration(minutes: 12),
          totalDuration: Duration(minutes: 25),
          isRunning: true,
          themeStyle: CandleThemeStyle.classic,
          size: 180,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    final before = _dynamicPainter(tester);
    expect(before.isRunning, isTrue);

    await tester.pumpWidget(
      _app(
        const RealisticCandleTimer(
          remainingDuration: Duration(minutes: 12),
          totalDuration: Duration(minutes: 25),
          isRunning: false,
          isPaused: true,
          themeStyle: CandleThemeStyle.classic,
          size: 180,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 50));
    final pausedA = _dynamicPainter(tester);
    expect(pausedA.isPaused, isTrue);
    expect(pausedA.flameVisual, CandleFlameVisual.flicker);
    final progressAtPause = pausedA.progress;
    final flickerA = pausedA.flickerT;

    await tester.pump(const Duration(milliseconds: 350));
    final pausedB = _dynamicPainter(tester);
    expect(pausedB.progress, closeTo(progressAtPause, 0.0001));
    expect(pausedB.flameVisual, CandleFlameVisual.flicker);
    expect(pausedB.flickerT, isNot(closeTo(flickerA, 0.0001)));
    expect(tester.takeException(), isNull);
  });

  testWidgets('reset and finish emit smoke and stop the flame', (tester) async {
    await tester.pumpWidget(
      _app(
        const RealisticCandleTimer(
          remainingDuration: Duration(minutes: 12),
          totalDuration: Duration(minutes: 25),
          isRunning: true,
          themeStyle: CandleThemeStyle.ocean,
          size: 180,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    expect(_dynamicPainter(tester).smokeT, 1.0);
    expect(_dynamicPainter(tester).flameVisual, CandleFlameVisual.flicker);

    // Reset: running -> idle full candle.
    await tester.pumpWidget(
      _app(
        const RealisticCandleTimer(
          remainingDuration: Duration(minutes: 25),
          totalDuration: Duration(minutes: 25),
          isRunning: false,
          themeStyle: CandleThemeStyle.ocean,
          size: 180,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final resetSmoke = _dynamicPainter(tester);
    expect(resetSmoke.flameVisual, CandleFlameVisual.off);
    expect(resetSmoke.smokeT, lessThan(1.0));
    await tester.pump(const Duration(milliseconds: 500));
    expect(_dynamicPainter(tester).smokeT, greaterThan(resetSmoke.smokeT));
    await tester.pump(const Duration(milliseconds: 2200));
    expect(_dynamicPainter(tester).smokeT, closeTo(1.0, 0.01));

    // Finish: completion shrinks the flame, then smoke fades, callback once.
    var completedCallbacks = 0;
    await tester.pumpWidget(
      _app(
        RealisticCandleTimer(
          remainingDuration: const Duration(minutes: 5),
          totalDuration: const Duration(minutes: 25),
          isRunning: true,
          themeStyle: CandleThemeStyle.obsidian,
          size: 180,
          onAnimationComplete: () => completedCallbacks++,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pumpWidget(
      _app(
        RealisticCandleTimer(
          remainingDuration: Duration.zero,
          totalDuration: const Duration(minutes: 25),
          isRunning: false,
          themeStyle: CandleThemeStyle.obsidian,
          size: 180,
          onAnimationComplete: () => completedCallbacks++,
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));
    final finishing = _dynamicPainter(tester);
    expect(finishing.extinguish, greaterThan(0));
    expect(finishing.smokeT, lessThan(1));
    await tester.pump(const Duration(milliseconds: 800));
    final extinguished = _dynamicPainter(tester);
    expect(extinguished.extinguish, greaterThan(0.99));
    expect(extinguished.flameVisual, CandleFlameVisual.off);
    expect(completedCallbacks, 1);
    await tester.pump(const Duration(milliseconds: 1800));
    expect(_dynamicPainter(tester).smokeT, closeTo(1.0, 0.02));
    expect(completedCallbacks, 1);
  });

  testWidgets('animations stop while hidden or backgrounded', (tester) async {
    Widget build({required bool enabled}) {
      return MaterialApp(
        theme: AppTheme.dark(),
        home: Scaffold(
          body: Center(
            child: TickerMode(
              enabled: enabled,
              child: const RealisticCandleTimer(
                remainingDuration: Duration(minutes: 12),
                totalDuration: Duration(minutes: 25),
                isRunning: true,
                themeStyle: CandleThemeStyle.forest,
                size: 160,
              ),
            ),
          ),
        ),
      );
    }

    await tester.pumpWidget(build(enabled: true));
    await tester.pump(const Duration(milliseconds: 250));
    final visibleA = _dynamicPainter(tester).flickerT;
    await tester.pump(const Duration(milliseconds: 300));
    expect(_dynamicPainter(tester).flickerT, isNot(closeTo(visibleA, 0.001)));

    // Hidden behind another route / offstage TickerMode.
    await tester.pumpWidget(build(enabled: false));
    await tester.pump(const Duration(milliseconds: 50));
    final hiddenA = _dynamicPainter(tester).flickerT;
    await tester.pump(const Duration(milliseconds: 500));
    expect(_dynamicPainter(tester).flickerT, closeTo(hiddenA, 0.001));

    await tester.pumpWidget(build(enabled: true));
    await tester.pump(const Duration(milliseconds: 50));
    final resumedA = _dynamicPainter(tester).flickerT;
    await tester.pump(const Duration(milliseconds: 300));
    expect(_dynamicPainter(tester).flickerT, isNot(closeTo(resumedA, 0.001)));

    // App backgrounded lifecycle.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(milliseconds: 50));
    final bgA = _dynamicPainter(tester).flickerT;
    await tester.pump(const Duration(milliseconds: 500));
    expect(_dynamicPainter(tester).flickerT, closeTo(bgA, 0.001));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(milliseconds: 50));
    final fgA = _dynamicPainter(tester).flickerT;
    await tester.pump(const Duration(milliseconds: 300));
    expect(_dynamicPainter(tester).flickerT, isNot(closeTo(fgA, 0.001)));
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });

  testWidgets('candle picker shows an actual lit thumbnail per theme', (
    tester,
  ) async {
    final harness = (await tester.runAsync(() async {
      final harness = await createHarness();
      await harness.container.read(sharedPreferencesProvider.future);
      await harness.container.read(appSettingsProvider.notifier).load();
      await harness.container
          .read(appSettingsProvider.notifier)
          .patch(
            (s) => s.copyWith(
              timerVisualStyle: TimerVisualStyle.candle,
              candleTheme: CandleThemeStyle.classic,
              candleAnimation: CandleAnimation.gentle,
            ),
          );
      return harness;
    }))!;
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: harness.container,
        child: MaterialApp(
          theme: AppTheme.dark(),
          darkTheme: AppTheme.dark(),
          home: const TimerSettingsScreen(),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));

    final royalLabel = find.text('Royal');
    await tester.scrollUntilVisible(
      royalLabel,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final previews = tester
        .widgetList<RealisticCandleTimer>(find.byType(RealisticCandleTimer))
        .toList();
    expect(previews.length, CandleThemeStyle.values.length);
    expect(
      previews.map((p) => p.themeStyle).toSet(),
      CandleThemeStyle.values.toSet(),
    );
    for (final preview in previews) {
      expect(preview.preview, isTrue);
      expect(
        preview.remainingDuration,
        const Duration(minutes: 12, seconds: 30),
      );
      expect(preview.totalDuration, const Duration(minutes: 25));
    }
    // Thumbnails are lit previews, not idle unlit candles.
    final dynamicPainters = tester
        .widgetList<CustomPaint>(find.byType(CustomPaint))
        .map((w) => w.painter)
        .whereType<CandleDynamicPainter>()
        .toList();
    expect(dynamicPainters.length, greaterThanOrEqualTo(2));
    expect(
      dynamicPainters.every(
        (p) =>
            p.flameVisual != CandleFlameVisual.off &&
            p.litAmount > 0.9 &&
            p.progress == 0.5,
      ),
      isTrue,
    );

    await tester.ensureVisible(royalLabel);
    await tester.pumpAndSettle();
    await tester.tap(royalLabel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    expect(
      harness.container.read(appSettingsProvider).candleTheme,
      CandleThemeStyle.royal,
    );
    final saved = await tester.runAsync(
      () => SettingsRepository(harness.db).load(),
    );
    expect(saved!.candleTheme, CandleThemeStyle.royal);
    expect(tester.takeException(), isNull);
  });

  test('equivalent candle themes keep static holder layers cached', () {
    final a = CandleTheme.forStyle(CandleThemeStyle.rose)
        .forSession(SessionType.focus);
    final b = CandleTheme.forStyle(CandleThemeStyle.rose)
        .forSession(SessionType.focus);
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(
      CandleBackdropPainter(theme: b)
          .shouldRepaint(CandleBackdropPainter(theme: a)),
      isFalse,
    );
    expect(
      CandleFrontPainter(theme: b).shouldRepaint(CandleFrontPainter(theme: a)),
      isFalse,
    );
    final dynamicA = CandleDynamicPainter(
      theme: a,
      progress: 0.5,
      flameVisual: CandleFlameVisual.flicker,
      flickerT: 0.4,
      sway: 0.1,
      flameScale: 1,
      glowBoost: 0.05,
      extinguish: 0,
      litAmount: 1,
      smokeT: 1,
      isRunning: true,
      isPaused: false,
    );
    final dynamicB = CandleDynamicPainter(
      theme: b,
      progress: 0.5,
      flameVisual: CandleFlameVisual.flicker,
      flickerT: 0.4,
      sway: 0.1,
      flameScale: 1,
      glowBoost: 0.05,
      extinguish: 0,
      litAmount: 1,
      smokeT: 1,
      isRunning: true,
      isPaused: false,
    );
    expect(dynamicB.shouldRepaint(dynamicA), isFalse);
  });
}
