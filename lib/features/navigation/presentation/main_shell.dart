import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/features/timer/presentation/timer_providers.dart';

/// Bottom-navigation shell with a clear active indicator and automatic
/// navigation to the timer completion screen.
class MainShell extends ConsumerStatefulWidget {
  const MainShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  ConsumerState<MainShell> createState() => _MainShellState();
}

class _MainShellState extends ConsumerState<MainShell> {
  String? _pushedCompletionId;

  void _pushCompletion(String sessionId) {
    if (_pushedCompletionId == sessionId || !mounted) return;
    _pushedCompletionId = sessionId;
    context.push('/timer/completed/$sessionId');
  }

  @override
  void initState() {
    super.initState();
    final pending = ref.read(timerControllerProvider).lastCompleted;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(timerControllerProvider.notifier).initialize();
      if (pending != null && mounted) {
        _pushCompletion(pending.id);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<TimerUiState>(timerControllerProvider, (previous, next) {
      final completed = next.lastCompleted;
      if (completed != null && previous?.lastCompleted?.id != completed.id) {
        _pushCompletion(completed.id);
      }
    });

    final theme = Theme.of(context);
    final index = widget.navigationShell.currentIndex;
    const items = <(IconData, IconData, String)>[
      (LucideIcons.home, LucideIcons.flame, 'Home'),
      (LucideIcons.history, LucideIcons.history, 'History'),
      (LucideIcons.stickyNote, LucideIcons.stickyNote, 'Notes'),
      (LucideIcons.settings, LucideIcons.settings, 'Settings'),
    ];

    return Scaffold(
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 280),
        switchInCurve: Curves.easeOutCubic,
        switchOutCurve: Curves.easeInCubic,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(begin: const Offset(0.01, 0), end: Offset.zero).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey<int>(index),
          child: widget.navigationShell,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: index,
        onDestinationSelected: widget.navigationShell.goBranch,
        height: 72,
        destinations: List<NavigationDestination>.generate(items.length, (i) {
          final item = items[i];
          final selected = i == index;
          return NavigationDestination(
            icon: AnimatedScale(
              duration: const Duration(milliseconds: 180),
              scale: selected ? 1.08 : 1.0,
              curve: Curves.easeOutBack,
              child: Icon(item.$1),
            ),
            selectedIcon: AnimatedScale(
              duration: const Duration(milliseconds: 220),
              scale: 1.12,
              curve: Curves.easeOutBack,
              child: Icon(item.$2),
            ),
            label: item.$3,
          );
        }),
      ),
      floatingActionButton: _buildFab(theme),
    );
  }

  Widget? _buildFab(ThemeData theme) {
    if (widget.navigationShell.currentIndex != 2) return null;
    return AnimatedScale(
      duration: const Duration(milliseconds: 220),
      scale: 1,
      child: FloatingActionButton(
        onPressed: () => context.push('/notes/new'),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        tooltip: 'Add note',
        child: const Icon(LucideIcons.plus),
      ),
    );
  }
}
