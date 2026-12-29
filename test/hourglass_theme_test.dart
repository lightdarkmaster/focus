import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/database/database_migrations.dart';
import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/settings/data/settings_repository.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/settings/presentation/screens/timer_settings_screen.dart';
import 'package:focus/features/timer/domain/hourglass_theme.dart';
import 'package:focus/features/timer/widgets/hourglass_painter.dart';
import 'package:focus/features/timer/widgets/realistic_hourglass_timer.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  test('hourglass theme defaults, legacy ids and persistence', () {
    final defaults = AppSettings.fromSettingEntries(<String, String>{});
    expect(defaults.hourglassTheme, HourglassThemeStyle.classicAmber);
    expect(defaults.hourglassSandColor, HourglassSandColor.matchTheme);
    expect(defaults.hourglassFrameStyle, HourglassFrameStyle.matchTheme);

    final legacyCases = <String, HourglassThemeStyle>{
      'classicHourglass': HourglassThemeStyle.classicAmber,
      'goldenHourglass': HourglassThemeStyle.classicAmber,
      'vintageHourglass': HourglassThemeStyle.classicAmber,
      'minimalistHourglass': HourglassThemeStyle.ocean,
      'oceanBlueHourglass': HourglassThemeStyle.ocean,
      'woodenRusticHourglass': HourglassThemeStyle.forest,
      'roseGoldHourglass': HourglassThemeStyle.rose,
      'obsidianHourglass': HourglassThemeStyle.obsidian,
      'not_a_theme': HourglassThemeStyle.classicAmber,
    };
    for (final entry in legacyCases.entries) {
      final parsed = AppSettings.fromSettingEntries(<String, String>{
        AppConstants.keyHourglassTheme: entry.key,
      });
      expect(parsed.hourglassTheme, entry.value, reason: entry.key);
    }

    for (final style in HourglassThemeStyle.values) {
      final settings = AppSettings.fromSettingEntries(<String, String>{
        AppConstants.keyHourglassTheme: style.name,
      });
      expect(settings.hourglassTheme, style);
      final entries = settings.toSettingEntries();
      expect(entries[AppConstants.keyHourglassTheme], style.name);
      expect(AppSettings.fromSettingEntries(entries).hourglassTheme, style);
    }
  });

  test('six redesigned hourglass themes expose distinct structures', () {
    expect(HourglassThemeStyle.values.length, 6);
    expect(HourglassThemeStyle.values.map((s) => s.label).toList(), <String>[
      'Classic Amber',
      'Ocean',
      'Forest',
      'Rose',
      'Obsidian',
      'Royal',
    ]);
    for (final style in HourglassThemeStyle.values) {
      expect(style.description, isNotEmpty);
      final theme = HourglassTheme.forStyle(style);
      expect(theme.label, style.label);
      expect(theme.description, style.description);
      expect(theme.style, style);
      final pathBounds = theme.glassPath(theme.geometryFor(280)).getBounds();
      expect(pathBounds.width, greaterThan(0));
      expect(pathBounds.height, greaterThan(0));
    }

    final themes = HourglassTheme.values;
    expect(
      themes.map((t) => t.frameStyle).toSet().length,
      themes.length,
      reason: 'Each theme must have a unique frame silhouette.',
    );
    expect(
      themes.map((t) => t.glassShape).toSet().length,
      themes.length,
      reason: 'Each theme must have a unique glass profile.',
    );
    expect(
      themes.map((t) => (t.sand, t.sandDark, t.sandHighlight)).toSet().length,
      themes.length,
    );
    expect(
      themes.map((t) => t.materials.glassTint).toSet().length,
      themes.length,
    );
    expect(themes.map((t) => t.neckWidth).toSet().length, themes.length);
    expect(
      themes.firstWhere((t) => t.style == HourglassThemeStyle.forest).grainSize,
      greaterThan(
        themes.firstWhere((t) => t.style == HourglassThemeStyle.rose).grainSize,
      ),
    );
    expect(
      themes
          .firstWhere((t) => t.style == HourglassThemeStyle.ocean)
          .sandTexture,
      HourglassSandTexture.beachShell,
    );
    expect(
      themes
          .firstWhere((t) => t.style == HourglassThemeStyle.forest)
          .sandTexture,
      HourglassSandTexture.coarseGrain,
    );
    expect(
      themes.firstWhere((t) => t.style == HourglassThemeStyle.rose).sandTexture,
      HourglassSandTexture.fineShimmer,
    );
    expect(
      themes
          .firstWhere((t) => t.style == HourglassThemeStyle.obsidian)
          .sandTexture,
      HourglassSandTexture.volcanicGlint,
    );
    expect(
      themes
          .firstWhere((t) => t.style == HourglassThemeStyle.royal)
          .sandTexture,
      HourglassSandTexture.royalPurple,
    );
  });

  test('glass geometry drives sand clipping and grain placement', () {
    const size = 280.0;
    for (final theme in HourglassTheme.values) {
      final g = theme.geometryFor(size);
      final bounds = g.glassPath.getBounds();
      expect(bounds.left, greaterThanOrEqualTo(0));
      expect(bounds.right, lessThanOrEqualTo(size));
      expect(bounds.top, greaterThanOrEqualTo(0));
      expect(bounds.bottom, lessThanOrEqualTo(size * 1.28));

      // Every profile is widest at the bulb and narrow at the neck.
      expect(g.halfWidthAt(g.midY), closeTo(g.neckW, 0.001));
      expect(g.halfWidthAt(g.topY), lessThanOrEqualTo(g.bulbW + 0.001));

      for (final progress in const <double>[0.0, 0.5, 1.0]) {
        final total = (size * 4.2 * theme.grainDensity).round().clamp(
          180,
          2000,
        );
        final grains = generateHourglassGrains(
          theme: theme,
          progress: progress,
          isRunning: false,
          flowT: 0,
          size: size,
        );
        expect(grains.length, total);
        expect(
          grains.where((gr) => gr.y <= g.neckTopY).length,
          (total * progress).round(),
        );
        for (final grain in grains) {
          expect(
            g.containsPoint(grain.x, grain.y),
            isTrue,
            reason:
                '${theme.label} grain leaked outside glass at p=$progress '
                '(${grain.x.toStringAsFixed(1)}, ${grain.y.toStringAsFixed(1)})',
          );
        }

        final upper = g.upperSandPath(progress);
        final lower = g.lowerSandPath(progress);
        if (progress <= 0.002) {
          expect(upper.computeMetrics().isEmpty, isTrue);
        } else {
          expect(upper.computeMetrics().isEmpty, isFalse);
          final ub = upper.getBounds();
          expect(ub.left, greaterThanOrEqualTo(bounds.left - 0.5));
          expect(ub.right, lessThanOrEqualTo(bounds.right + 0.5));
          expect(ub.top, greaterThanOrEqualTo(bounds.top - 0.5));
          expect(ub.bottom, lessThanOrEqualTo(g.neckTopY + 0.51));
        }
        if (progress >= 0.998) {
          expect(lower.computeMetrics().isEmpty, isTrue);
        } else {
          expect(lower.computeMetrics().isEmpty, isFalse);
          final lb = lower.getBounds();
          expect(lb.left, greaterThanOrEqualTo(bounds.left - 0.5));
          expect(lb.right, lessThanOrEqualTo(bounds.right + 0.5));
          expect(lb.top, greaterThanOrEqualTo(g.neckBottomY - 0.51));
          expect(lb.bottom, lessThanOrEqualTo(bounds.bottom + 0.5));
        }
      }

      // Deterministic geometry and grain generation.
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
    }
  });

  test('sand grain size and texture vary by theme', () {
    const size = 280.0;
    HourglassTheme byStyle(HourglassThemeStyle style) =>
        HourglassTheme.forStyle(style);

    double averageRadius(HourglassTheme theme) {
      final grains = generateHourglassGrains(
        theme: theme,
        progress: 0.5,
        isRunning: false,
        flowT: 0,
        size: size,
      );
      return grains.fold<double>(0, (sum, g) => sum + g.radius) / grains.length;
    }

    final forest = byStyle(HourglassThemeStyle.forest);
    final rose = byStyle(HourglassThemeStyle.rose);
    final classic = byStyle(HourglassThemeStyle.classicAmber);
    expect(averageRadius(forest), greaterThan(averageRadius(classic) * 1.4));
    expect(averageRadius(classic), greaterThan(averageRadius(rose) * 1.2));

    // Distinct texture markers appear in the generated grain population.
    List<HourglassSandGrain> grainsOf(HourglassTheme theme) =>
        generateHourglassGrains(
          theme: theme,
          progress: 0.5,
          isRunning: false,
          flowT: 0,
          size: size,
        );

    expect(
      grainsOf(byStyle(HourglassThemeStyle.ocean))
          .any((g) => g.kind == HourglassGrainKind.fleck),
      isTrue,
    );
    expect(
      grainsOf(byStyle(HourglassThemeStyle.forest))
          .any((g) => g.kind == HourglassGrainKind.fleck),
      isTrue,
    );
    for (final style in const <HourglassThemeStyle>[
      HourglassThemeStyle.rose,
      HourglassThemeStyle.obsidian,
      HourglassThemeStyle.royal,
    ]) {
      expect(
        grainsOf(byStyle(style)).any((g) => g.kind == HourglassGrainKind.glint),
        isTrue,
        reason: '${style.label} should shimmer/glint',
      );
    }
  });

  testWidgets('theme picker shows an actual thumbnail for every theme', (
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
              timerVisualStyle: TimerVisualStyle.hourglass,
              hourglassTheme: HourglassThemeStyle.classicAmber,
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

    final oceanLabel = find.text('Ocean');
    await tester.scrollUntilVisible(
      oceanLabel,
      300,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pumpAndSettle();

    final previews = tester
        .widgetList<RealisticHourglassTimer>(
          find.byType(RealisticHourglassTimer),
        )
        .toList();
    expect(previews.length, HourglassThemeStyle.values.length);
    expect(
      previews.map((preview) => preview.themeStyle).toSet(),
      HourglassThemeStyle.values.toSet(),
    );
    for (final preview in previews) {
      expect(
        preview.remainingDuration,
        const Duration(minutes: 12, seconds: 30),
      );
      expect(preview.totalDuration, const Duration(minutes: 25));
      expect(preview.particlesEnabled, isFalse);
    }

    await tester.ensureVisible(oceanLabel);
    await tester.pumpAndSettle();
    await tester.tap(oceanLabel);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    expect(
      harness.container.read(appSettingsProvider).hourglassTheme,
      HourglassThemeStyle.ocean,
    );
    final saved = await tester.runAsync(
      () => SettingsRepository(harness.db).load(),
    );
    expect(saved!.hourglassTheme, HourglassThemeStyle.ocean);
    expect(tester.takeException(), isNull);
  });

  test('theme overrides keep silhouette and update sand grain type', () {
    final rose = HourglassTheme.forStyle(HourglassThemeStyle.rose);
    final whiteSand = rose.withOverrides(sandColor: HourglassSandColor.white);
    expect(whiteSand.frameStyle, rose.frameStyle);
    expect(whiteSand.glassShape, rose.glassShape);
    expect(whiteSand.grainSize, isNot(rose.grainSize));
    expect(whiteSand.sandTexture, HourglassSandTexture.beachShell);
    expect(whiteSand.sand, isNot(rose.sand));

    final woodFinish = rose.withOverrides(frameStyle: HourglassFrameStyle.wood);
    expect(woodFinish.frameStyle, rose.frameStyle);
    expect(woodFinish.primaryMaterial, HourglassMaterialKind.wood);
    expect(woodFinish.materials.frameDark, isNot(rose.materials.frameDark));
  });

  test('rebuilt equivalent themes do not repaint cached static layers', () {
    final a = HourglassTheme.forStyle(HourglassThemeStyle.royal)
        .withOverrides(sandColor: HourglassSandColor.matchTheme);
    final b = HourglassTheme.forStyle(HourglassThemeStyle.royal)
        .withOverrides(sandColor: HourglassSandColor.matchTheme);
    expect(a, b);
    expect(a.hashCode, b.hashCode);

    expect(
      HourglassBackdropPainter(theme: b)
          .shouldRepaint(HourglassBackdropPainter(theme: a)),
      isFalse,
    );
    expect(
      HourglassFrontPainter(theme: b)
          .shouldRepaint(HourglassFrontPainter(theme: a)),
      isFalse,
    );
    final grains = generateHourglassGrains(
      theme: a,
      progress: 0.5,
      isRunning: false,
      flowT: 0,
      size: 280,
    );
    expect(
      HourglassSandPainter(
        theme: b,
        grains: grains,
        progress: 0.5,
      ).shouldRepaint(
        HourglassSandPainter(theme: a, grains: grains, progress: 0.5),
      ),
      isFalse,
    );
  });

  test('v3 migration resets legacy forced overrides and theme ids', () async {
    final fileName =
        'hourglass_migration_${DateTime.now().microsecondsSinceEpoch}.db';
    final path = p.join(await databaseFactoryFfi.getDatabasesPath(), fileName);
    addTearDown(() => databaseFactoryFfi.deleteDatabase(path));
    final v2 = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: 2,
        onCreate: (db, _) => DatabaseMigrations.run(db, 0, 2),
      ),
    );
    final now = DateTime.now().toUtc().toIso8601String();
    for (final entry in <String, String>{
      AppConstants.keyHourglassSandColor: HourglassSandColor.golden.name,
      AppConstants.keyHourglassFrameStyle: HourglassFrameStyle.wood.name,
      AppConstants.keyHourglassTheme: 'roseGoldHourglass',
    }.entries) {
      await v2.insert('app_settings', <String, Object?>{
        'setting_key': entry.key,
        'setting_value': entry.value,
        'updated_at': now,
      });
    }
    await v2.close();

    final upgraded = await databaseFactoryFfi.openDatabase(
      path,
      options: OpenDatabaseOptions(
        version: DatabaseMigrations.currentVersion,
        onUpgrade: (db, from, to) => DatabaseMigrations.run(db, from, to),
      ),
    );
    final rows = await upgraded.query('app_settings');
    final values = <String, String>{
      for (final row in rows)
        row['setting_key'] as String: row['setting_value'] as String,
    };
    expect(values[AppConstants.keyHourglassSandColor], 'matchTheme');
    expect(values[AppConstants.keyHourglassFrameStyle], 'matchTheme');
    expect(values[AppConstants.keyHourglassTheme], 'rose');
    await upgraded.close();
  });

  testWidgets('running hourglass simulation ticks safely for every theme', (
    tester,
  ) async {
    for (final style in HourglassThemeStyle.values) {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(
              child: RealisticHourglassTimer(
                remainingDuration: const Duration(minutes: 24),
                totalDuration: const Duration(minutes: 25),
                isRunning: true,
                themeStyle: style,
                size: 160,
              ),
            ),
          ),
        ),
      );
      await tester.pump();
      for (var frame = 0; frame < 30; frame++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(tester.takeException(), isNull, reason: style.label);

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.dark(),
          home: Scaffold(
            body: Center(
              child: RealisticHourglassTimer(
                remainingDuration: const Duration(minutes: 24),
                totalDuration: const Duration(minutes: 25),
                isRunning: false,
                isPaused: true,
                themeStyle: style,
                size: 160,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 200));
      expect(tester.takeException(), isNull, reason: '${style.label} paused');
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
