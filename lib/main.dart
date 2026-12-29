import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_theme.dart';
import 'package:focus/features/navigation/presentation/app_router.dart';
import 'package:focus/features/settings/domain/app_settings.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ProviderScope(child: CandleFocusApp()));
}

class CandleFocusApp extends ConsumerStatefulWidget {
  const CandleFocusApp({super.key});

  @override
  ConsumerState<CandleFocusApp> createState() => _CandleFocusAppState();
}

class _CandleFocusAppState extends ConsumerState<CandleFocusApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(appSettingsProvider.notifier).load();
      ref.read(timerControllerProvider.notifier).initialize();
      // Warm up onboarding state so the splash transition is immediate.
      ref.read(onboardingCompletedProvider.future);
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(timerControllerProvider.notifier).handleLifecycle(state);
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    final settings = ref.watch(appSettingsProvider);

    Color? accent;
    if (settings.customAccentColorValue != null) {
      accent = Color(settings.customAccentColorValue!);
    } else {
      switch (settings.colorTheme) {
        case AppColorTheme.candleAmber:
          accent = null;
          break;
        case AppColorTheme.oceanBlue:
          accent = const Color(0xFF4A90B8);
          break;
        case AppColorTheme.forestGreen:
          accent = const Color(0xFF6A9A6A);
          break;
        case AppColorTheme.rose:
          accent = const Color(0xFFC97B84);
          break;
        case AppColorTheme.lavender:
          accent = const Color(0xFF9A8AC0);
          break;
        case AppColorTheme.pureBlack:
          accent = const Color(0xFFD4A373);
          break;
      }
    }
    final amoled = settings.colorTheme == AppColorTheme.pureBlack;
    final fontFamily = settings.fontFamily.fontFamily;

    return MaterialApp.router(
      title: 'Candle Focus',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(
        accent: accent,
        fontFamily: fontFamily,
        amoled: false,
      ),
      darkTheme: AppTheme.dark(
        accent: accent,
        fontFamily: fontFamily,
        amoled: amoled,
      ),
      themeMode: themeMode,
      routerConfig: router,
      builder: (context, child) {
        final mq = MediaQuery.of(context);
        return MediaQuery(
          data: mq.copyWith(
            textScaler: TextScaler.linear(settings.textScale.factor),
          ),
          child: child ?? const SizedBox.shrink(),
        );
      },
    );
  }
}
