import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:focus/features/timer/data/active_timer_repository.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/widgets/candle_timer_widget.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

Widget wrapWithApp(Widget child, ProviderContainer container) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      home: Scaffold(body: child),
    ),
  );
}

// Opening the database does real file IO, so set up outside the fake clock.
Future<TestHarness> createWidgetHarness(WidgetTester tester) async {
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
  // The default FFI factory answers from another isolate, which never completes
  // under testWidgets' fake clock.
  setUpAll(() {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('dark and light themes expose exact candlelight palette', (
    tester,
  ) async {
    final dark = AppTheme.dark();
    expect(dark.colorScheme.surface, AppColors.darkSurface);
    expect(dark.colorScheme.primary, AppColors.darkPrimary);
    expect(dark.extension<AppPalette>()!.success, AppColors.darkSuccess);

    final light = AppTheme.light();
    expect(light.scaffoldBackgroundColor, AppColors.lightBackground);
    expect(light.colorScheme.primary, AppColors.lightPrimary);
    expect(light.colorScheme.onSurface, AppColors.lightText);
  });

  testWidgets('candle timer starts, persists active state, and can pause', (
    tester,
  ) async {
    final harness = await createWidgetHarness(tester);

    await tester.pumpWidget(
      wrapWithApp(const CandleTimerWidget(expanded: true), harness.container),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('25:00'), findsOneWidget);
    expect(find.textContaining('Light Candle'), findsOneWidget);

    await tester.tap(find.textContaining('Light Candle'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text('Pause'), findsOneWidget);
    final active = await ActiveTimerRepository(harness.db).load();
    expect(active, isNotNull);
    expect(active!.plannedDuration, 1500);

    await tester.tap(find.text('Pause'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Paused'), findsOneWidget);
    expect(find.text('Resume'), findsOneWidget);
  });

  testWidgets('analytics screen renders real session totals and a chart', (
    tester,
  ) async {
    final harness = await createWidgetHarness(tester);

    final now = DateTime.now();
    final repo = TimerSessionRepository(harness.db);
    await repo.save(
      sampleSession(
        id: 'widget-focus-1',
        start: DateTime(now.year, now.month, now.day, 9),
        completed: 1500,
      ),
    );
    await repo.save(
      sampleSession(
        id: 'widget-focus-2',
        start: DateTime(now.year, now.month, now.day, 11),
        completed: 1500,
      ),
    );

    await tester.pumpWidget(
      wrapWithApp(const AnalyticsScreen(), harness.container),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Total focus'), findsOneWidget);
    expect(find.text('0.8h'), findsOneWidget);
    expect(find.text('2'), findsWidgets);
    expect(find.text('Last 7 days'), findsOneWidget);

    await tester.tap(find.text('Weekly'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));
    expect(find.text('Last 6 weeks'), findsOneWidget);
  });
}
