import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:focus/shared/widgets/app_icons.dart';
import 'package:material_ui/material_ui.dart';

import 'package:focus/core/theme/app_colors.dart';
import 'package:focus/features/timer/presentation/timer_providers.dart';

/// Floating glass bottom navigation shell.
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

    final index = widget.navigationShell.currentIndex;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final media = MediaQuery.of(context);
    final bottomInset = media.padding.bottom;
    final keyboardOpen = media.viewInsets.bottom > 0;
    const navHeight = 72.0;
    final navBottom = ((bottomInset > 0 ? bottomInset - 4 : 12).clamp(
      10.0,
      28.0,
    )).toDouble();
    final contentBottomPadding = keyboardOpen
        ? 0.0
        : navHeight + navBottom + 24;

    const items = <_NavItemData>[
      _NavItemData(LucideIcons.home, LucideIcons.flame, 'Home'),
      _NavItemData(LucideIcons.history, LucideIcons.history, 'History'),
      _NavItemData(LucideIcons.stickyNote, LucideIcons.stickyNote, 'Notes'),
      _NavItemData(LucideIcons.settings, LucideIcons.settings, 'Settings'),
    ];

    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: true,
      body: Stack(
        children: <Widget>[
          // Content with bottom padding so nothing hides behind the floating nav.
          AnimatedPadding(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOut,
            padding: EdgeInsets.only(bottom: contentBottomPadding),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SlideTransition(
                  position: Tween<Offset>(
                    begin: const Offset(0.01, 0),
                    end: Offset.zero,
                  ).animate(animation),
                  child: child,
                ),
              ),
              child: KeyedSubtree(
                key: ValueKey<int>(index),
                child: widget.navigationShell,
              ),
            ),
          ),
          // Floating nav (hidden when keyboard is open to avoid overlap)
          AnimatedPositioned(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            left: 16,
            right: 16,
            bottom: keyboardOpen ? -(navHeight + 40) : navBottom,
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 180),
              opacity: keyboardOpen ? 0.0 : 1.0,
              child: IgnorePointer(
                ignoring: keyboardOpen,
                child: _GlassBottomNav(
                  index: index,
                  items: items,
                  onSelect: widget.navigationShell.goBranch,
                  isDark: isDark,
                ),
              ),
            ),
          ),
          // FAB for notes, positioned above the nav
          if (index == 2)
            AnimatedPositioned(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              right: 24,
              bottom: keyboardOpen ? 16 : (navBottom + navHeight + 16),
              child: _GlassFab(
                onPressed: () => context.push('/notes/new'),
                icon: LucideIcons.plus,
                label: 'Add note',
              ),
            ),
        ],
      ),
    );
  }
}

class _NavItemData {
  const _NavItemData(this.icon, this.selectedIcon, this.label);
  final IconData icon;
  final IconData selectedIcon;
  final String label;
}

class _GlassBottomNav extends StatelessWidget {
  const _GlassBottomNav({
    required this.index,
    required this.items,
    required this.onSelect,
    required this.isDark,
  });

  final int index;
  final List<_NavItemData> items;
  final ValueChanged<int> onSelect;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;
    final fill = isDark
        ? const Color(0xFF2A2623).withValues(alpha: 0.55)
        : Colors.white.withValues(alpha: 0.62);
    final border = isDark
        ? Colors.white.withValues(alpha: 0.12)
        : Colors.white.withValues(alpha: 0.70);

    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          height: 72,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28),
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: <Color>[
                fill.withValues(alpha: (fill.a + 0.08).clamp(0.0, 1.0)),
                fill,
              ],
            ),
            border: Border.all(color: border, width: 1),
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: Colors.black.withValues(alpha: isDark ? 0.35 : 0.10),
                blurRadius: 28,
                offset: const Offset(0, 12),
                spreadRadius: -4,
              ),
              BoxShadow(
                color: primary.withValues(alpha: isDark ? 0.08 : 0.06),
                blurRadius: 24,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: List<Widget>.generate(items.length, (i) {
              final item = items[i];
              final selected = i == index;
              return Expanded(
                child: _GlassNavItem(
                  icon: item.icon,
                  selectedIcon: item.selectedIcon,
                  label: item.label,
                  selected: selected,
                  primary: primary,
                  muted: muted,
                  onTap: () => onSelect(i),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _GlassNavItem extends StatelessWidget {
  const _GlassNavItem({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.selected,
    required this.primary,
    required this.muted,
    required this.onTap,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final bool selected;
  final Color primary;
  final Color muted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              color: selected
                  ? primary.withValues(alpha: isDark ? 0.14 : 0.10)
                  : Colors.transparent,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                AnimatedScale(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOutBack,
                  scale: selected ? 1.08 : 1.0,
                  child: Icon(
                    selected ? selectedIcon : icon,
                    size: 22,
                    color: selected ? primary : muted,
                  ),
                ),
                const SizedBox(height: 3),
                Flexible(
                  child: AnimatedDefaultTextStyle(
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOut,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                      color: selected ? primary : muted,
                      letterSpacing: 0.1,
                      height: 1.1,
                    ),
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textScaler: TextScaler.noScaling,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _GlassFab extends StatelessWidget {
  const _GlassFab({
    required this.onPressed,
    required this.icon,
    required this.label,
  });
  final VoidCallback onPressed;
  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primary = theme.colorScheme.primary;
    final isDark = theme.brightness == Brightness.dark;
    return Tooltip(
      message: label,
      child: GestureDetector(
        onTap: onPressed,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
            child: Container(
              width: 58,
              height: 58,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(18),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: <Color>[
                    primary.withValues(alpha: isDark ? 0.85 : 0.90),
                    primary.withValues(alpha: isDark ? 0.65 : 0.75),
                  ],
                ),
                border: Border.all(
                  color: Colors.white.withValues(alpha: isDark ? 0.18 : 0.45),
                  width: 1,
                ),
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: primary.withValues(alpha: 0.35),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Icon(
                icon,
                color: isDark ? AppColors.darkBackground : Colors.white,
                size: 24,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
