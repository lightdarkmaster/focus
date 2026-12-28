import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/candle_flame.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> {
  Timer? _timer;
  bool _navigated = false;

  @override
  void initState() {
    super.initState();
    // Warm up core providers and give the candle a brief moment to glow.
    _timer = Timer(const Duration(milliseconds: 850), _navigate);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _navigate() async {
    if (!mounted || _navigated) return;
    _navigated = true;
    try {
      await ref.read(timerControllerProvider.notifier).initialize();
    } catch (_) {}
    final completed = await ref.read(onboardingCompletedProvider.future);
    if (!mounted) return;
    context.go(completed ? '/home' : '/onboarding');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: RadialGradient(
            center: const Alignment(0, -0.15),
            radius: 0.85,
            colors: <Color>[
              theme.colorScheme.primary.withValues(alpha: 0.16),
              theme.scaffoldBackgroundColor,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const CandleFlame(size: 62),
              const SizedBox(height: 24),
              Text(
                AppConstants.appName,
                style: theme.textTheme.displayMedium?.copyWith(
                  fontSize: 32,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                AppConstants.appTagline,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 40),
              SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: theme.colorScheme.primary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
