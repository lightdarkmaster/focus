import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/analytics/presentation/analytics_providers.dart';
import 'package:focus/features/analytics/presentation/screens/analytics_screen.dart';
import 'package:focus/features/history/presentation/history_providers.dart';
import 'package:focus/features/history/presentation/screens/history_screen.dart';
import 'package:focus/features/history/presentation/screens/session_detail_screen.dart';
import 'package:focus/features/history/presentation/screens/session_edit_screen.dart';
import 'package:focus/features/home/presentation/screens/home_screen.dart';
import 'package:focus/features/notes/data/notes_repository.dart';
import 'package:focus/features/notes/domain/note.dart';
import 'package:focus/features/notes/presentation/notes_providers.dart';
import 'package:focus/features/notes/presentation/screens/note_editor_screen.dart';
import 'package:focus/features/notes/presentation/screens/notes_screen.dart';
import 'package:focus/features/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:focus/features/presets/domain/timer_preset.dart';
import 'package:focus/features/presets/presentation/presets_providers.dart';
import 'package:focus/features/presets/presentation/screens/preset_editor_screen.dart';
import 'package:focus/features/presets/presentation/screens/presets_screen.dart';
import 'package:focus/features/settings/presentation/screens/about_screen.dart';
import 'package:focus/features/settings/presentation/screens/appearance_settings_screen.dart';
import 'package:focus/features/settings/presentation/screens/data_management_screen.dart';
import 'package:focus/features/settings/presentation/screens/notifications_settings_screen.dart';
import 'package:focus/features/settings/presentation/screens/settings_screen.dart';
import 'package:focus/features/settings/presentation/screens/timer_settings_screen.dart';
import 'package:focus/features/timer/data/timer_session_repository.dart';
import 'package:focus/features/timer/presentation/screens/completion_screen.dart';
import 'package:focus/features/timer/presentation/screens/timer_screen.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

Widget _wrap(
  Widget child,
  ProviderContainer container, {
  double textScale = 1.3,
}) {
  return UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.dark(),
      darkTheme: AppTheme.dark(),
      builder: (context, widget) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(textScaler: TextScaler.linear(textScale)),
          child: widget ?? const SizedBox.shrink(),
        );
      },
      home: child,
    ),
  );
}

void main() {
  setUpAll(() {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  Future<TestHarness> harnessFor(WidgetTester tester) async {
    final harness = (await tester.runAsync(() async {
      final harness = await createHarness();
      await harness.container.read(sharedPreferencesProvider.future);
      await harness.container.read(appSettingsProvider.notifier).load();
      return harness;
    }))!;
    addTearDown(harness.dispose);
    return harness;
  }

  Future<void> pumpAt(
    WidgetTester tester,
    Widget screen,
    TestHarness harness, {
    Size size = const Size(320, 568),
    double textScale = 1.3,
  }) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      FlutterError.dumpErrorToConsole(details, forceReport: true);
      previous?.call(details);
    };
    try {
      await tester.pumpWidget(
        _wrap(screen, harness.container, textScale: textScale),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
    } finally {
      FlutterError.onError = previous;
    }
    expect(tester.takeException(), isNull);
  }

  Future<void> scrollThrough(
    WidgetTester tester,
    Widget screen,
    TestHarness harness, {
    int steps = 8,
  }) async {
    await pumpAt(tester, screen, harness);
    final scrollable = find.byType(Scrollable).first;
    final previous = FlutterError.onError;
    FlutterError.onError = (details) {
      FlutterError.dumpErrorToConsole(details, forceReport: true);
      previous?.call(details);
    };
    try {
      for (var i = 0; i < steps; i++) {
        await tester.drag(scrollable, const Offset(0, -400));
        await tester.pump(const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: 'step $i of $screen');
      }
    } finally {
      FlutterError.onError = previous;
    }
  }

  testWidgets('home renders on small viewport with large text', (tester) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const HomeScreen(), harness);
    expect(find.text('Candle Focus'), findsOneWidget);
  });

  testWidgets('history renders on small viewport with large text', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await tester.runAsync(() async {
      await TimerSessionRepository(harness.db)
          .save(sampleSession(id: 'layout-session', completed: 1500));
    });
    await pumpAt(tester, const HistoryScreen(), harness);
    expect(find.text('History'), findsOneWidget);
  });

  testWidgets('notes renders on small viewport with large text', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const NotesScreen(), harness);
    expect(find.text('Notes'), findsOneWidget);
  });

  testWidgets('settings screens render on small viewport with large text', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const SettingsScreen(), harness);
    await pumpAt(tester, const AppearanceSettingsScreen(), harness);
    await pumpAt(tester, const TimerSettingsScreen(), harness);
  });

  testWidgets('analytics renders on small viewport with large text', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const AnalyticsScreen(), harness);
    expect(find.text('Analytics'), findsOneWidget);
  });

  testWidgets('session detail and edit render with long data', (tester) async {
    final harness = await harnessFor(tester);
    await tester.runAsync(() async {
      final sessions = TimerSessionRepository(harness.db);
      final start = DateTime.now().subtract(const Duration(days: 2));
      await sessions.save(
        sampleSession(
          id: 'detail-session',
          start: start,
          completed: 7200,
          planned: 7200,
        ),
      );
      await NotesRepository(harness.db).create(
        Note(
          id: 'detail-note',
          title: 'A very long session note title that keeps going on and on',
          content: 'Long reflections ' * 40,
          category: NoteCategory.work,
          isFavorite: true,
          isArchived: false,
          sessionId: 'detail-session',
          createdAt: start,
          updatedAt: start,
        ),
      );
    });
    await pumpAt(
      tester,
      const SessionDetailScreen(sessionId: 'detail-session'),
      harness,
    );
    expect(find.text('Session Details'), findsOneWidget);
    await pumpAt(
      tester,
      const SessionEditScreen(sessionId: 'detail-session'),
      harness,
    );
    expect(find.text('Edit Session'), findsOneWidget);
  });

  testWidgets('secondary settings screens render on small viewport', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const NotificationsSettingsScreen(), harness);
    await pumpAt(tester, const DataManagementScreen(), harness);
    await pumpAt(tester, const AboutScreen(), harness);
  });

  testWidgets('editor, presets, onboarding and timer screens render', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const NoteEditorScreen(), harness);
    await pumpAt(tester, const PresetEditorScreen(), harness);
    await pumpAt(tester, const PresetsScreen(), harness);
    await pumpAt(tester, const OnboardingScreen(), harness);
    await pumpAt(tester, const TimerScreen(), harness);
  });

  testWidgets('completion screen renders with a completed session', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await tester.runAsync(() async {
      await TimerSessionRepository(harness.db).save(
        sampleSession(id: 'completion-layout', completed: 1500, planned: 1500),
      );
    });
    await pumpAt(
      tester,
      const CompletionScreen(sessionId: 'completion-layout'),
      harness,
    );
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  testWidgets('all onboarding pages fit or scroll on small viewport', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await pumpAt(tester, const OnboardingScreen(), harness);
    expect(find.text('A calmer way to focus'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Choose your first focus'), findsOneWidget);
    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();
    expect(find.text('Set a daily intention'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('lazily built settings content scrolls without overflow', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    for (final screen in const <Widget>[
      SettingsScreen(),
      AppearanceSettingsScreen(),
      TimerSettingsScreen(),
      NotificationsSettingsScreen(),
      DataManagementScreen(),
      AboutScreen(),
    ]) {
      await scrollThrough(tester, screen, harness, steps: 10);
    }
  });

  testWidgets('long list content scrolls without overflow', (tester) async {
    final harness = await harnessFor(tester);
    await tester.runAsync(() async {
      final sessions = TimerSessionRepository(harness.db);
      final notes = NotesRepository(harness.db);
      final start = DateTime.now().subtract(const Duration(days: 3));
      for (var i = 0; i < 12; i++) {
        final id = 'many-$i';
        await sessions.save(
          sampleSession(
            id: id,
            start: start.add(Duration(hours: i * 2)),
            completed: 1500 + i * 60,
            planned: 3600,
          ),
        );
        await notes.create(
          Note(
            id: 'many-note-$i',
            title: 'A long note title number $i that stretches across the tile',
            content: 'Reflection paragraph ' * 20,
            category: NoteCategory.values[i % NoteCategory.values.length],
            isFavorite: i.isEven,
            isArchived: false,
            sessionId: id,
            createdAt: start.add(Duration(hours: i)),
            updatedAt: start.add(Duration(hours: i)),
          ),
        );
      }
      await harness.container.read(sessionHistoryProvider.notifier).load();
      await harness.container.read(notesNotifierProvider.notifier).load();
      await harness.container.read(productivityStatsProvider.future);
      await harness.container.read(dailyTotalsProvider.future);
    });
    await scrollThrough(tester, const HomeScreen(), harness, steps: 8);
    await scrollThrough(tester, const HistoryScreen(), harness, steps: 12);
    await scrollThrough(tester, const NotesScreen(), harness, steps: 12);
    await scrollThrough(tester, const AnalyticsScreen(), harness, steps: 6);
  });

  testWidgets('secondary screen bodies scroll without overflow', (
    tester,
  ) async {
    final harness = await harnessFor(tester);
    await tester.runAsync(() async {
      final start = DateTime.now().subtract(const Duration(days: 1));
      await TimerSessionRepository(harness.db).save(
        sampleSession(
          id: 'scroll-session',
          start: start,
          completed: 7200,
          planned: 7200,
        ),
      );
      await NotesRepository(harness.db).create(
        Note(
          id: 'scroll-note',
          title: 'Scrollable note with a deliberately long title to wrap',
          content: 'Long body paragraph ' * 50,
          category: NoteCategory.study,
          isFavorite: false,
          isArchived: false,
          sessionId: 'scroll-session',
          createdAt: start,
          updatedAt: start,
        ),
      );
      final preset = TimerPreset(
        id: 'custom-scroll-preset',
        name: 'A long custom preset name that wraps across the card header',
        focusDuration: 45,
        shortBreakDuration: 8,
        longBreakDuration: 20,
        longBreakInterval: 3,
        isDefault: false,
        isSystem: false,
        createdAt: start,
        updatedAt: start,
      );
      await harness.db.insert('timer_presets', preset.toMap());
      await harness.container.read(presetsNotifierProvider.notifier).load();
      await harness.container.read(sessionHistoryProvider.notifier).load();
      await harness.container.read(notesNotifierProvider.notifier).load();
      await harness.container.read(productivityStatsProvider.future);
    });
    await scrollThrough(
      tester,
      const CompletionScreen(sessionId: 'scroll-session'),
      harness,
      steps: 6,
    );
    await scrollThrough(
      tester,
      const SessionDetailScreen(sessionId: 'scroll-session'),
      harness,
      steps: 6,
    );
    await scrollThrough(
      tester,
      const SessionEditScreen(sessionId: 'scroll-session'),
      harness,
      steps: 6,
    );
    await scrollThrough(tester, const NoteEditorScreen(), harness, steps: 6);
    await scrollThrough(
      tester,
      const NoteEditorScreen(noteId: 'scroll-note'),
      harness,
      steps: 6,
    );
    await scrollThrough(tester, const PresetEditorScreen(), harness, steps: 6);
    await scrollThrough(tester, const PresetsScreen(), harness, steps: 8);
    expect(find.textContaining('A long custom preset name'), findsOneWidget);
    await scrollThrough(tester, const TimerScreen(), harness, steps: 6);
  });

  testWidgets('screens tolerate 1.6x system text scaling', (tester) async {
    final harness = await harnessFor(tester);
    for (final screen in const <Widget>[
      HomeScreen(),
      HistoryScreen(),
      NotesScreen(),
      SettingsScreen(),
      AppearanceSettingsScreen(),
      TimerSettingsScreen(),
      NotificationsSettingsScreen(),
      DataManagementScreen(),
      AboutScreen(),
      TimerScreen(),
      NoteEditorScreen(),
      PresetEditorScreen(),
      OnboardingScreen(),
    ]) {
      await pumpAt(tester, screen, harness, textScale: 1.6);
    }
  });

  testWidgets('screens render in landscape without overflow', (tester) async {
    final harness = await harnessFor(tester);
    await tester.runAsync(() async {
      await TimerSessionRepository(harness.db)
          .save(sampleSession(id: 'landscape-session', completed: 1500));
    });
    const landscape = Size(640, 320);
    for (final screen in const <Widget>[
      HomeScreen(),
      HistoryScreen(),
      NotesScreen(),
      AnalyticsScreen(),
      TimerScreen(),
      SettingsScreen(),
      AppearanceSettingsScreen(),
      TimerSettingsScreen(),
      NotificationsSettingsScreen(),
      DataManagementScreen(),
      AboutScreen(),
      NoteEditorScreen(),
      PresetEditorScreen(),
      PresetsScreen(),
      OnboardingScreen(),
    ]) {
      await pumpAt(tester, screen, harness, size: landscape);
    }
  });
}
