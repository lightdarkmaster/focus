import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/constants/app_constants.dart';
import 'package:focus/core/theme/app_typography.dart';
import 'package:focus/core/utils/duration_utils.dart';
import 'package:focus/shared/providers/app_providers.dart';
import 'package:focus/shared/widgets/app_card.dart';
import 'package:focus/shared/widgets/candle_flame.dart';

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _page = 0;
  int _focusMinutes = AppConstants.defaultFocusMinutes;
  int _dailyGoalMinutes = AppConstants.defaultDailyGoalSeconds ~/ 60;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(appSettingsProvider);
    _focusMinutes = settings.focusDurationMinutes.clamp(5, 90);
    _dailyGoalMinutes = (settings.dailyFocusGoalSeconds ~/ 60).clamp(30, 480);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _next() {
    if (_page < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 320),
        curve: Curves.easeOutCubic,
      );
    } else {
      _finish();
    }
  }

  Future<void> _skip() async {
    try {
      final repo = await ref.read(onboardingRepositoryProvider.future);
      await repo.completeOnboarding();
      ref.invalidate(onboardingCompletedProvider);
    } catch (_) {
      // Onboarding will simply be offered again next launch.
    }
    if (mounted) context.go('/home');
  }

  Future<void> _finish() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(appSettingsProvider.notifier)
          .completeOnboarding(
            focusMinutes: _focusMinutes,
            dailyGoalMinutes: _dailyGoalMinutes,
          );
      if (mounted) context.go('/home');
    } catch (_) {
      if (mounted) {
        setState(() => _saving = false);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Could not save preferences. Please retry.'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: <Widget>[
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _saving ? null : _skip,
                child: const Text('Skip'),
              ),
            ),
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) => setState(() => _page = index),
                children: <Widget>[
                  _welcomePage(theme),
                  _focusPage(theme),
                  _goalPage(theme),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 12, 24, 28),
              child: Column(
                children: <Widget>[
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List<Widget>.generate(3, (index) {
                      final active = index == _page;
                      return AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: active ? 24 : 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: active
                              ? theme.colorScheme.primary
                              : theme.colorScheme.primary.withValues(
                                  alpha: 0.25,
                                ),
                          borderRadius: BorderRadius.circular(4),
                        ),
                      );
                    }),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton(
                      onPressed: _saving ? null : _next,
                      child: _saving
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(_page == 2 ? 'Begin focusing' : 'Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Keeps onboarding content vertically centered on regular screens while
  /// allowing it to scroll on short viewports or with large text scaling.
  Widget _scrollablePage({
    required double horizontalPadding,
    required List<Widget> children,
  }) {
    return CustomScrollView(
      slivers: <Widget>[
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: horizontalPadding),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: children,
            ),
          ),
        ),
      ],
    );
  }

  Widget _welcomePage(ThemeData theme) {
    return _scrollablePage(
      horizontalPadding: 32,
      children: <Widget>[
        Container(
          width: 180,
          height: 220,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: theme.colorScheme.primary.withValues(alpha: 0.08),
          ),
          child: const Center(child: CandleFlame(size: 76)),
        ),
        const SizedBox(height: 32),
        Text(
          'A calmer way to focus',
          style: theme.textTheme.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 14),
        Text(
          'Light a candle, settle into one task, and let time pass gently. '
          'Your sessions, notes, and progress stay private on this device.',
          style: theme.textTheme.bodyLarge,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _focusPage(ThemeData theme) {
    return _scrollablePage(
      horizontalPadding: 24,
      children: <Widget>[
        Icon(LucideIcons.timer, size: 42, color: theme.colorScheme.primary),
        const SizedBox(height: 20),
        Text(
          'Choose your first focus',
          style: theme.textTheme.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'You can fine-tune breaks and presets any time in Settings.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        AppCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: <Widget>[
              Text(
                DurationUtilsX.clock(_focusMinutes * 60),
                style: AppTypography.timerDigits(
                  theme.colorScheme.primary,
                  size: 52,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'minutes per focus session',
                style: theme.textTheme.bodySmall,
              ),
              const SizedBox(height: 18),
              Slider(
                value: _focusMinutes.toDouble(),
                min: 5,
                max: 90,
                divisions: 17,
                label: '$_focusMinutes min',
                onChanged: (value) =>
                    setState(() => _focusMinutes = value.round()),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('5 min', style: theme.textTheme.labelSmall),
                  Text('90 min', style: theme.textTheme.labelSmall),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _goalPage(ThemeData theme) {
    return _scrollablePage(
      horizontalPadding: 24,
      children: <Widget>[
        Icon(LucideIcons.target, size: 42, color: theme.colorScheme.primary),
        const SizedBox(height: 20),
        Text(
          'Set a daily intention',
          style: theme.textTheme.displayMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 12),
        Text(
          'A gentle target to aim for — not a rule. Every minute counts.',
          style: theme.textTheme.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        AppCard(
          padding: const EdgeInsets.all(22),
          child: Column(
            children: <Widget>[
              Text(
                DurationUtilsX.compact(_dailyGoalMinutes * 60),
                style: AppTypography.timerDigits(
                  theme.colorScheme.primary,
                  size: 52,
                ),
              ),
              const SizedBox(height: 6),
              Text('daily focus goal', style: theme.textTheme.bodySmall),
              const SizedBox(height: 18),
              Slider(
                value: _dailyGoalMinutes.toDouble(),
                min: 30,
                max: 480,
                divisions: 30,
                label: '$_dailyGoalMinutes min',
                onChanged: (value) =>
                    setState(() => _dailyGoalMinutes = value.round()),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text('30 min', style: theme.textTheme.labelSmall),
                  Text('8 hours', style: theme.textTheme.labelSmall),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}
