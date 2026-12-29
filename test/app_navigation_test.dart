import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/navigation/presentation/app_router.dart';
import 'package:focus/shared/providers/app_providers.dart';

import 'test_helpers.dart';

void main() {
  setUpAll(() {
    initTestSqlite();
    databaseFactory = databaseFactoryFfiNoIsolate;
  });

  testWidgets('switching bottom navigation tabs does not throw', (
    tester,
  ) async {
    final harness = (await tester.runAsync(() async {
      final harness = await createHarness();
      SharedPreferences.setMockInitialValues(<String, Object>{
        AppConstants.prefOnboardingCompleted: true,
      });
      await harness.container.read(sharedPreferencesProvider.future);
      await harness.container.read(appSettingsProvider.notifier).load();
      return harness;
    }))!;
    addTearDown(harness.dispose);

    final router = harness.container.read(appRouterProvider);
    addTearDown(router.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: harness.container,
        child: MaterialApp.router(
          theme: AppTheme.dark(),
          darkTheme: AppTheme.dark(),
          themeMode: ThemeMode.dark,
          routerConfig: router,
        ),
      ),
    );

    // Navigate directly past the splash timer.
    router.go('/home');
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));

    expect(find.text('Home'), findsWidgets);

    // Switch tabs and pump into the AnimatedSwitcher transition.
    await tester.tap(find.text('History'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Notes').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 500));

    await tester.tap(find.text('Settings').last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 150));
    await tester.pump(const Duration(milliseconds: 500));

    expect(tester.takeException(), isNull);
  });
}
