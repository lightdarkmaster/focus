import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/services/keep_screen_on_service.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/main.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

class _FakeKeepScreenOnService extends KeepScreenOnService {
  _FakeKeepScreenOnService();

  final List<bool> calls = <bool>[];

  @override
  Future<bool> setEnabled(bool enabled) async {
    calls.add(enabled);
    return true;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('keep screen on service forwards flag to platform channel', () async {
    const service = KeepScreenOnService();
    final calls = <MethodCall>[];
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(KeepScreenOnService.channelName),
          (call) async {
            calls.add(call);
            return null;
          },
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel(KeepScreenOnService.channelName),
            null,
          ),
    );

    expect(await service.setEnabled(true), isTrue);
    expect(await service.setEnabled(false), isTrue);
    expect(calls.map((c) => c.method), <String>[
      'setKeepScreenOn',
      'setKeepScreenOn',
    ]);
    expect(calls.map((c) => c.arguments), <Object?>[true, false]);
  });

  test('keep screen on service degrades safely without a platform', () async {
    const service = KeepScreenOnService();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(
          const MethodChannel(KeepScreenOnService.channelName),
          (call) async => throw MissingPluginException(),
        );
    addTearDown(
      () => TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(
            const MethodChannel(KeepScreenOnService.channelName),
            null,
          ),
    );

    expect(await service.setEnabled(true), isFalse);
  });

  testWidgets('app toggles keep screen on with running session', (
    tester,
  ) async {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
    final fake = _FakeKeepScreenOnService();
    final harness = (await tester.runAsync(() async {
      final base = await createHarness();
      base.container.dispose();
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppConstants.prefOnboardingCompleted: true,
      });
      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(base.db),
          notificationServiceProvider.overrideWithValue(
            FakeNotificationService(),
          ),
          keepScreenOnServiceProvider.overrideWithValue(fake),
        ],
      );
      await container.read(sharedPreferencesProvider.future);
      await container.read(appSettingsProvider.notifier).load();
      return TestHarness(base.db, container);
    }))!;
    addTearDown(harness.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: harness.container,
        child: const CandleFocusApp(),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 2));

    await tester.runAsync(() async {
      await harness.container
          .read(appSettingsProvider.notifier)
          .patch((s) => s.copyWith(keepScreenOn: true));
    });
    await tester.pump();
    expect(fake.calls, isEmpty);

    await tester.runAsync(() async {
      await harness.container
          .read(timerControllerProvider.notifier)
          .start(plannedSeconds: 60);
    });
    await tester.pump();
    expect(fake.calls, <bool>[true]);

    await tester.runAsync(() async {
      await harness.container.read(timerControllerProvider.notifier).pause();
    });
    await tester.pump();
    expect(fake.calls, <bool>[true, false]);

    await tester.runAsync(() async {
      await harness.container.read(timerControllerProvider.notifier).reset();
    });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump();
  });
}
